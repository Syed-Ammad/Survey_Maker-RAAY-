# RAAY Security & Threat Model (OWASP MASVS-Aligned)

## Assets Protected
- User phone verification & account uniqueness
- Credit balances, wallets, and ledger integrity
- Survey response authenticity & respondent privacy (no PII exposed to researchers)
- Share tokens and invite-only passcodes
- Gemini API key & HMAC pepper (server secrets only)

## Threat Model & Mitigations

| Threat / Abuse Case | Mitigation |
|---|---|
| **Fake accounts & multi-accounting** | Phone-OTP authentication only; one account per verified Pakistani mobile number; 5-attempt lockout & resend cooldown. |
| **Duplicate / low-effort responses** | Hard blocks (one response per account per survey, owner blocked, live-only) + quality checks (`TOO_FAST`, `ATTENTION_FAIL`, `STRAIGHT_LINING`, `DUPLICATE_DEVICE`, `DUPLICATE_TEXT`). No auto-rejection: researchers review flags and respondents can appeal. |
| **Client-side credit or status tampering** | Server-authoritative design: `firebase/firestore.rules` denies all client writes to `wallets`, `ledger`, `responses`, `publicProfiles`, and `shares`. Mutations occur only in Cloud Functions (or mock repositories behind the same interface). |
| **Device privacy leakage** | Raw Android IDs and IPs are never stored; only HMAC-SHA256 server-peppered digests (`deviceHash`, `ipHash`). IP is a warning-only soft signal. |
| **CSV formula injection** | `CsvSafe.sanitizeCell` prefixes any cell starting with `=`, `+`, `-`, `@`, `\t`, or `\r` with `'`, and escapes quotes/newlines. |
| **Link scraping / brute-force passcodes** | 128-bit `Random.secure()` base64url share tokens; invite passcodes stored using slow hashes (`scrypt` in Functions / iterated SHA-256 in mock) with 5-attempt lockout for 15 minutes; link regeneration revokes old tokens. |
| **AI prompt injection** | User study descriptions are passed strictly as data to `generateSurveyDraft`; strict JSON schema parsing; Gemini API key lives only in Cloud Functions secrets, never in the APK. |
| **Tampered APK / insecure transport** | Release builds enable R8 minify/shrink and `--obfuscate --split-debug-info`; `AndroidManifest.xml` restricts permissions to `INTERNET` only, sets `allowBackup="false"` and `usesCleartextTraffic="false"`; Firebase callable functions enforce Play Integrity App Check. |
