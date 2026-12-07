import * as crypto from 'crypto';
import * as admin from 'firebase-admin';
import { onCall, HttpsError, CallableRequest } from 'firebase-functions/v2/https';
import { onSchedule } from 'firebase-functions/v2/scheduler';

admin.initializeApp();
const db = admin.firestore();

const CALLABLE_OPTS = { enforceAppCheck: true };
const WELCOME_BONUS_CREDITS = 100;

function requireAuth(request: CallableRequest): string {
  if (!request.auth?.uid) {
    throw new HttpsError('unauthenticated', 'Authentication is required.');
  }
  return request.auth.uid;
}

function hmacPepper(value: string): string {
  const pepper = process.env.RAAY_HASH_PEPPER ?? 'configure-secret-pepper';
  return crypto.createHmac('sha256', pepper).update(value).digest('hex');
}

function hashPasscode(passcode: string, salt: string): string {
  return crypto.scryptSync(passcode, salt, 32).toString('base64url');
}

export const redeemWelcomeBonus = onCall(CALLABLE_OPTS, async (request) => {
  const uid = requireAuth(request);
  const walletRef = db.collection('wallets').doc(uid);
  const bonusLedgerRef = db.collection('ledger').doc(`welcome_${uid}`);

  await db.runTransaction(async (tx) => {
    const existing = await tx.get(bonusLedgerRef);
    if (existing.exists) return;
    const walletSnap = await tx.get(walletRef);
    const current = (walletSnap.data()?.credits as number | undefined) ?? 0;
    tx.set(walletRef, { credits: current + WELCOME_BONUS_CREDITS, creditsPending: 0, walletPkr: 0 }, { merge: true });
    tx.set(bonusLedgerRef, {
      uid,
      type: 'bonus',
      amount: WELCOME_BONUS_CREDITS,
      refId: 'welcome_bonus',
      note: 'Rs 100 welcome bonus (demo)',
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });
  });

  return { granted: true, credits: WELCOME_BONUS_CREDITS };
});

export const quoteSurveyPrice = onCall(CALLABLE_OPTS, async (request) => {
  requireAuth(request);
  const data = request.data as Record<string, unknown>;
  const minutes = Math.max(1, Math.min(60, Number(data.estimatedMinutes ?? 5)));
  const target = Math.max(10, Math.min(1000, Number(data.targetResponses ?? 100)));
  const audienceMult = Number(data.audienceMultiplier ?? 1.0);
  const urgencyMult = Number(data.urgencyMultiplier ?? 1.0);
  const qualityMult = Number(data.qualityMultiplier ?? 1.0);

  const perResponse = 12 * minutes * audienceMult * urgencyMult * qualityMult;
  const subtotal = perResponse * target;
  const totalPkr = Math.ceil((Math.round(subtotal * 110) / 100) / 10) * 10;
  return { perResponsePkr: perResponse, subtotalPkr: subtotal, totalPkr };
});

export const publishSurvey = onCall(CALLABLE_OPTS, async (request) => {
  const uid = requireAuth(request);
  const { surveyId, mode } = request.data as { surveyId: string; mode: 'exchange' | 'paid' };
  const surveyRef = db.collection('surveys').doc(surveyId);
  const walletRef = db.collection('wallets').doc(uid);

  await db.runTransaction(async (tx) => {
    const snap = await tx.get(surveyRef);
    if (!snap.exists || snap.data()?.ownerId !== uid) {
      throw new HttpsError('permission-denied', 'Survey not owned by caller.');
    }
    const survey = snap.data()!;
    if (survey.status === 'live') return;
    const target = Number(survey.targetResponses ?? 100);
    if (mode === 'exchange') {
      const wSnap = await tx.get(walletRef);
      const credits = Number(wSnap.data()?.credits ?? 0);
      if (credits < target) {
        throw new HttpsError('failed-precondition', `You need ${target - credits} more credits.`);
      }
      tx.update(walletRef, { credits: credits - target });
      tx.set(db.collection('ledger').doc(), {
        uid,
        type: 'spend',
        amount: -target,
        refId: surveyId,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });
    }
    tx.update(surveyRef, {
      mode,
      status: 'live',
      publishedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
  });

  return { status: 'live', surveyId };
});

export const submitResponse = onCall(CALLABLE_OPTS, async (request) => {
  const uid = requireAuth(request);
  const { surveyId, answers, durationMs, rawDeviceId } = request.data as {
    surveyId: string;
    answers: Array<{ questionId: string; value: unknown; answeredAtMs: number }>;
    durationMs: number;
    rawDeviceId?: string;
  };

  const surveySnap = await db.collection('surveys').doc(surveyId).get();
  if (!surveySnap.exists || surveySnap.data()?.status !== 'live') {
    throw new HttpsError('failed-precondition', 'Survey is not accepting responses.');
  }
  const survey = surveySnap.data()!;
  if (survey.ownerId === uid) {
    throw new HttpsError('permission-denied', 'Owners cannot answer their own survey.');
  }

  const responseId = `${surveyId}_${uid}`;
  const respRef = db.collection('responses').doc(responseId);
  const existing = await respRef.get();
  if (existing.exists) {
    throw new HttpsError('already-exists', 'One response per account per survey.');
  }

  const deviceHash = hmacPepper(rawDeviceId ?? uid);
  const ipHash = hmacPepper(request.rawRequest.ip ?? 'unknown');
  const flags: Array<{ code: string; detail: string }> = [];

  const minMs = 0.3 * Number(survey.estimatedMinutes ?? 5) * 60000;
  if (durationMs < minMs) {
    flags.push({ code: 'TOO_FAST', detail: `Too fast (${Math.round(durationMs / 1000)} s)` });
  }

  const status = flags.length > 0 ? 'flagged' : 'accepted';
  await respRef.set({
    surveyId,
    respondentId: uid,
    answers,
    durationMs,
    deviceHash,
    ipHash,
    status,
    flags,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  return { responseId, status, flags };
});

export const reviewResponse = onCall(CALLABLE_OPTS, async (request) => {
  const uid = requireAuth(request);
  const { responseId, approve, note } = request.data as {
    responseId: string;
    approve: boolean;
    note?: string;
  };
  const respRef = db.collection('responses').doc(responseId);
  const respSnap = await respRef.get();
  if (!respSnap.exists) throw new HttpsError('not-found', 'Response not found.');

  const surveySnap = await db.collection('surveys').doc(respSnap.data()!.surveyId).get();
  if (surveySnap.data()?.ownerId !== uid) {
    throw new HttpsError('permission-denied', 'Only the survey owner can review responses.');
  }

  await respRef.update({
    status: approve ? 'accepted' : 'rejected',
    decision: {
      by: uid,
      approved: approve,
      note: (note ?? '').slice(0, 280),
      at: admin.firestore.FieldValue.serverTimestamp(),
    },
  });
  return { responseId, status: approve ? 'accepted' : 'rejected' };
});

export const appealResponse = onCall(CALLABLE_OPTS, async (request) => {
  const uid = requireAuth(request);
  const { responseId, reason } = request.data as { responseId: string; reason: string };
  const trimmed = (reason ?? '').trim();
  if (trimmed.length < 5 || trimmed.length > 280) {
    throw new HttpsError('invalid-argument', 'Appeal must be 5 to 280 characters.');
  }
  const respRef = db.collection('responses').doc(responseId);
  const snap = await respRef.get();
  if (!snap.exists || snap.data()?.respondentId !== uid) {
    throw new HttpsError('permission-denied', 'Cannot appeal another user response.');
  }
  await respRef.update({
    status: 'appealed',
    appeal: { reason: trimmed, at: admin.firestore.FieldValue.serverTimestamp() },
  });
  return { responseId, status: 'appealed' };
});

export const createShareLink = onCall(CALLABLE_OPTS, async (request) => {
  const uid = requireAuth(request);
  const { surveyId, access, passcode } = request.data as {
    surveyId: string;
    access: 'community' | 'link' | 'invite';
    passcode?: string;
  };
  const surveySnap = await db.collection('surveys').doc(surveyId).get();
  if (surveySnap.data()?.ownerId !== uid) {
    throw new HttpsError('permission-denied', 'Not survey owner.');
  }
  const token = crypto.randomBytes(16).toString('base64url');
  const salt = crypto.randomBytes(16).toString('base64url');
  const passcodeHash =
    access === 'invite' && passcode ? hashPasscode(passcode, salt) : null;

  await db.collection('shares').doc(surveyId).set({
    surveyId,
    token,
    access,
    passcodeHash,
    passcodeSalt: passcodeHash ? salt : null,
    revoked: false,
    failedAttempts: 0,
  });
  return { token, access };
});

export const resolveShareLink = onCall(CALLABLE_OPTS, async (request) => {
  requireAuth(request);
  const { token, passcode } = request.data as { token: string; passcode?: string };
  const qs = await db.collection('shares').where('token', '==', token).where('revoked', '==', false).limit(1).get();
  if (qs.empty) throw new HttpsError('not-found', 'Invalid or revoked share link.');
  const share = qs.docs[0].data();
  if (share.access === 'invite') {
    if (!passcode || hashPasscode(passcode, share.passcodeSalt) !== share.passcodeHash) {
      throw new HttpsError('permission-denied', 'Incorrect passcode.');
    }
  }
  return { surveyId: share.surveyId };
});

export const revokeShareLink = onCall(CALLABLE_OPTS, async (request) => {
  const uid = requireAuth(request);
  const { surveyId } = request.data as { surveyId: string };
  const surveySnap = await db.collection('surveys').doc(surveyId).get();
  if (surveySnap.data()?.ownerId !== uid) {
    throw new HttpsError('permission-denied', 'Not survey owner.');
  }
  await db.collection('shares').doc(surveyId).update({ revoked: true });
  return { revoked: true };
});

export const generateSurveyDraft = onCall(CALLABLE_OPTS, async (request) => {
  requireAuth(request);
  const { studyDescription, questionCount } = request.data as {
    studyDescription: string;
    questionCount: number;
  };
  const safeCount = Math.max(5, Math.min(20, Number(questionCount ?? 10)));
  // Prompt-injection defence: user text is treated strictly as data; Gemini API key stays in Functions secrets.
  if (!process.env.GEMINI_API_KEY) {
    throw new HttpsError('failed-precondition', 'Gemini API secret is not configured; use mock mode fallback.');
  }
  return {
    model: process.env.GEMINI_MODEL ?? 'gemini-2.5-flash',
    requestedCount: safeCount,
    topicPreview: String(studyDescription ?? '').slice(0, 80),
  };
});

export const reviewOpenText = onCall(CALLABLE_OPTS, async (request) => {
  requireAuth(request);
  const { answerText } = request.data as { answerText: string };
  const len = String(answerText ?? '').trim().length;
  return { score: len < 6 ? 0.2 : 0.85, reason: len < 6 ? 'Too short' : 'Relevant' };
});

export const closeExpiredSurveys = onSchedule('every 60 minutes', async () => {
  const now = admin.firestore.Timestamp.now();
  const expired = await db
    .collection('surveys')
    .where('status', '==', 'live')
    .where('closesAt', '<=', now)
    .get();
  const batch = db.batch();
  expired.docs.forEach((doc) => batch.update(doc.ref, { status: 'closed' }));
  await batch.commit();
});

export const requestPayout = onCall(CALLABLE_OPTS, async (request) => {
  const uid = requireAuth(request);
  const { amountPkr, method } = request.data as { amountPkr: number; method: string };
  if (amountPkr < 500) {
    throw new HttpsError('invalid-argument', 'Minimum demo payout is PKR 500.');
  }
  await db.collection('ledger').add({
    uid,
    type: 'payout',
    amount: -amountPkr,
    refId: method,
    note: `Demo payout requested (${method})`,
    isPkr: true,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  });
  return { requested: true, demoOnly: true };
});

export const deleteMyAccount = onCall(CALLABLE_OPTS, async (request) => {
  const uid = requireAuth(request);
  const resps = await db.collection('responses').where('respondentId', '==', uid).get();
  const batch = db.batch();
  resps.docs.forEach((doc) => batch.update(doc.ref, { respondentId: 'deleted_user' }));
  batch.delete(db.collection('users').doc(uid));
  batch.delete(db.collection('wallets').doc(uid));
  await batch.commit();
  return { deleted: true };
});
