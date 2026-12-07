import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:raay/core/constants/economy.dart';
import 'package:raay/core/security/input_validators.dart';
import 'package:raay/data/models/models.dart';
import 'package:raay/data/repositories/mock/mock_seed.dart';
import 'package:raay/data/repositories/mock/mock_store.dart';
import 'package:raay/data/repositories/repositories.dart';

/// Real Firebase Phone OTP AuthRepository (active when `--dart-define=BACKEND=firebase`).
/// Never accepts a hardcoded demo OTP code.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._store, {fb.FirebaseAuth? firebaseAuth})
      : _auth = firebaseAuth ?? fb.FirebaseAuth.instance;

  final MockStore _store;
  final fb.FirebaseAuth _auth;

  String? _verificationId;
  int? _resendToken;

  @override
  AppUser? get currentUser {
    _store.ensureInitialized();
    return _store.currentUser;
  }

  @override
  Stream<AppUser?> watchUser() {
    _store.ensureInitialized();
    return _store.userStream;
  }

  @override
  Future<void> sendOtp(String phoneE164) async {
    _store.ensureInitialized();
    if (!InputValidators.isValidPkPhone(phoneE164)) {
      throw const RepositoryException(
        'Enter a valid Pakistani mobile number (3XX XXXXXXX).',
        code: 'invalid-phone',
      );
    }

    final completer = Completer<void>();

    await _auth.verifyPhoneNumber(
      phoneNumber: phoneE164,
      forceResendingToken: _resendToken,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (fb.PhoneAuthCredential credential) async {
        // Android auto-retrieval succeeded; sign in automatically if still waiting.
        try {
          await _auth.signInWithCredential(credential);
        } catch (_) {}
      },
      verificationFailed: (fb.FirebaseAuthException e) {
        if (!completer.isCompleted) {
          completer.completeError(
            RepositoryException(
              e.message ?? 'We could not send the SMS code. Check your number and try again.',
              code: e.code,
            ),
          );
        }
      },
      codeSent: (String verificationId, int? resendToken) {
        _verificationId = verificationId;
        _resendToken = resendToken;
        if (!completer.isCompleted) {
          completer.complete();
        }
      },
      codeAutoRetrievalTimeout: (String verificationId) {
        _verificationId = verificationId;
      },
    );

    return completer.future;
  }

  @override
  Future<({AppUser user, bool isNewAccount})> verifyOtp({
    required String phoneE164,
    required String code,
  }) async {
    _store.ensureInitialized();
    final verId = _verificationId;
    if (verId == null || verId.isEmpty) {
      throw const RepositoryException(
        'Please request a verification code first.',
        code: 'no-verification-id',
      );
    }

    try {
      final credential = fb.PhoneAuthProvider.credential(
        verificationId: verId,
        smsCode: code.trim(),
      );
      final userCred = await _auth.signInWithCredential(credential);
      final fbUser = userCred.user;
      if (fbUser == null) {
        throw const RepositoryException(
          'Verification failed. Please try again.',
          code: 'auth-failed',
        );
      }

      final uid = fbUser.uid;
      final existing = _store.users[uid];
      if (existing != null) {
        _store.currentUid = uid;
        await _store.persist();
        _store.notifyUser();
        return (user: existing, isNewAccount: false);
      }

      final now = DateTime.now();
      final newUser = AppUser(
        uid: uid,
        displayName: '',
        maskedPhone: InputValidators.maskPhone(phoneE164),
        language: 'en',
        phoneVerified: true,
        isDemo: false,
        createdAt: now,
        profileCompleted: false,
        tutorialSeen: false,
      );
      _store.users[uid] = newUser;
      _store.wallets[uid] = Wallet(
        uid: uid,
        credits: welcomeBonusDemoCredits,
        creditsPending: 0,
        walletPkr: 0,
      );
      _store.ledger.insert(
        0,
        LedgerEntry(
          id: 'led_bonus_${now.millisecondsSinceEpoch}',
          uid: uid,
          type: LedgerEntryType.bonus,
          amount: welcomeBonusDemoCredits,
          refId: 'welcome_bonus',
          note: 'Rs 100 welcome bonus (demo)',
          createdAt: now,
        ),
      );
      _store.addNotification(
        uid: uid,
        title: 'Welcome to RAAY!',
        body: 'Your phone is verified and Rs 100 demo credit has been added.',
        route: '/profile',
      );
      _store.currentUid = uid;
      await _store.persist();
      _store.notifyUser();
      return (user: newUser, isNewAccount: true);
    } on fb.FirebaseAuthException catch (e) {
      final msg = switch (e.code) {
        'invalid-verification-code' => 'Incorrect SMS code. Please check the 6 digits and try again.',
        'session-expired' => 'This code expired. Tap "Send code again" for a new SMS.',
        'too-many-requests' => 'Too many attempts. Please wait before trying again.',
        _ => e.message ?? 'Verification failed. Please try again.',
      };
      throw RepositoryException(msg, code: e.code);
    }
  }

  @override
  Future<AppUser> enterDemoMode() async {
    _store.ensureInitialized();
    final ayesha = _store.users[MockSeedData.ayeshaUid]!;
    final demoUser = ayesha.copyWith(isDemo: true);
    _store.users[MockSeedData.ayeshaUid] = demoUser;
    _store.currentUid = MockSeedData.ayeshaUid;
    await _store.persist();
    _store.notifyUser();
    return demoUser;
  }

  @override
  Future<AppUser> updateProfile({
    String? displayName,
    String? language,
    bool? notificationsOn,
    PayoutMethodConfig? payoutMethod,
    int? age,
    String? audienceGroup,
    String? city,
    String? institution,
    bool? profileCompleted,
    bool? tutorialSeen,
  }) async {
    _store.ensureInitialized();
    final user = _store.currentUser;
    if (user == null) {
      throw const RepositoryException('Please sign in first.', code: 'unauthenticated');
    }
    final updated = user.copyWith(
      displayName: displayName ?? user.displayName,
      language: language ?? user.language,
      notificationsOn: notificationsOn ?? user.notificationsOn,
      payoutMethod: payoutMethod ?? user.payoutMethod,
      age: age ?? user.age,
      audienceGroup: audienceGroup ?? user.audienceGroup,
      city: city ?? user.city,
      institution: institution ?? user.institution,
      profileCompleted: profileCompleted ?? user.profileCompleted,
      tutorialSeen: tutorialSeen ?? user.tutorialSeen,
    );
    _store.users[user.uid] = updated;
    await _store.persist();
    _store.notifyUser();
    return updated;
  }

  @override
  Future<AppUser> toggleBookmark(String surveyId) async {
    _store.ensureInitialized();
    final user = _store.currentUser;
    if (user == null) {
      throw const RepositoryException('Please sign in first.', code: 'unauthenticated');
    }
    final list = List<String>.from(user.bookmarkedSurveyIds);
    if (list.contains(surveyId)) {
      list.remove(surveyId);
    } else {
      list.add(surveyId);
    }
    final updated = user.copyWith(bookmarkedSurveyIds: list);
    _store.users[user.uid] = updated;
    await _store.persist();
    _store.notifyUser();
    return updated;
  }

  @override
  Future<void> switchAccountForTesting(String uid) async {
    throw const RepositoryException('Not available in Firebase mode.', code: 'unsupported');
  }

  @override
  Future<void> logout() async {
    _store.ensureInitialized();
    await _auth.signOut();
    _store.currentUid = null;
    await _store.persist();
    _store.notifyUser();
  }

  @override
  Future<void> deleteMyAccount() async {
    _store.ensureInitialized();
    final uid = _store.currentUid;
    try {
      await _auth.currentUser?.delete();
    } catch (_) {
      await _auth.signOut();
    }
    if (uid != null) {
      _store.users.remove(uid);
      _store.wallets.remove(uid);
      _store.ledger.removeWhere((e) => e.uid == uid);
    }
    _store.currentUid = null;
    await _store.persist();
    _store.notifyUser();
  }
}
