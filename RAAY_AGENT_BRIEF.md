# RAAY – Agent Build Brief

> Single source of truth for building the **RAAY** Android app (APK) with clean, tested, secure code.
> Written for a coding agent (Google Antigravity). Read the whole file before writing code.

---

## 0. For the human (not for the agent)

**Where to put this file.** Save it as `docs/RAAY_AGENT_BRIEF.md` in a new, empty repo folder.
Antigravity loads `AGENTS.md` (or `GEMINI.md`, or `.agents/rules/*.md`) from the workspace root and injects it into every prompt, so keep that file **short** and let it point here. Create `AGENTS.md` with this content:

```md
# AGENTS.md
Project: RAAY, an Android survey app (Flutter + Firebase, with a full offline mock mode).
Before doing anything, read docs/RAAY_AGENT_BRIEF.md completely. It is the source of truth.
Rules: work milestone by milestone (section 13); run `flutter analyze` and `flutter test` after each
milestone and fix failures before moving on; never commit secrets; never invent features that are not in the brief;
if the brief is silent, choose the simplest secure option and record it in docs/DECISIONS.md.
```

**First prompt to give the agent:**

```text
Read docs/RAAY_AGENT_BRIEF.md fully. First produce an implementation plan (folders, packages, milestone list)
and wait for my approval. Then build Milestone 0 and 1 only. Stop and show me the result before Milestone 2.
```

**What you must provide later (only when the agent asks):** the Android `applicationId` you want, a Firebase project (`google-services.json`, only for Firebase mode), and a Gemini API key (only for real AI mode, stored as a Cloud Functions secret, never in the app). The app runs fully without any of these in **mock mode** (the default), so you can always produce an APK.

**This is a portfolio project.** Payments are simulated. Say so clearly in the README.

---

## 1. Your role and working rules (agent)

1. You are a senior Android/Flutter engineer. Build exactly what this brief describes, nothing more, nothing less.
2. Work in the milestones of section 13. After every milestone: `flutter analyze` (zero issues), `flutter test` (all pass), run the app, and commit with a clear message (Conventional Commits).
3. Prefer small, readable files and clear names. No dead code, no TODOs left without a tracked entry in `docs/DECISIONS.md`.
4. Never put secrets, API keys, keystores or real phone numbers in the repo. Use `.env.example` and `--dart-define`.
5. Every screen must have loading, empty and error states (section 6.0). Every user-visible string goes through the localisation layer.
6. Security and HCI sections (5, 8, 9) are **requirements**, not suggestions.
7. If something is ambiguous, choose the simplest secure option, document it in `docs/DECISIONS.md`, and continue. Ask the human only when blocked (missing credentials or an irreversible choice).
8. Do not copy code or screens from other open-source projects. This brief was inspired by ideas from Formbricks, SurveyJS, LimeSurvey, OpnForm, ODK Collect and Jetsurvey. Write original code.

---

## 2. Product

### 2.1 What RAAY is
RAAY (Urdu رائے, "opinion") is an Android app that helps students and researchers **collect genuine survey responses**. A researcher builds a survey manually, from a template, or with AI; publishes it to a community of verified respondents using **Exchange** (earn credits by answering others' surveys) or **Paid** (simulated wallet); every response passes quality checks; the researcher reviews flagged responses; results are shown as charts and can be exported.

### 2.2 Problem
Researchers share survey links on WhatsApp or Facebook and mostly reach friends. Responses are duplicated, careless or fake, and the researcher cannot tell which are real. Paid panels cost money that students do not have.

### 2.3 Persona
**Ayesha Raza, 22**, final-year student. Goal: 150 genuine, unique responses from the right audience within a week without spending much. Frustration: WhatsApp links reach only friends, and she cannot tell which answers are real, duplicated or careless.

### 2.4 Roles (one account can be both)
- **Researcher**: creates, publishes, shares, reviews flagged responses, views results, exports.
- **Respondent**: browses surveys, answers, earns credits after the quality check, can appeal a rejection.

### 2.5 Collection modes
- **Exchange**: publishing costs credits; answering earns credits.
- **Paid**: price quote in PKR from length, audience, deadline and quality level. **Simulated only** (demo wallet, no real money).

### 2.6 Scope boundaries
| In scope | Out of scope |
|---|---|
| Android APK, Flutter, English plus optional Urdu | iOS, web respondent pages |
| Phone-OTP sign-up, demo account | Social login, email login |
| Manual builder, templates, AI draft | Real payment gateways |
| Exchange and simulated Paid | Real money withdrawals |
| Quality checks and researcher review | Automatic rejection without a human |
| Results charts, CSV export, share link and QR | Push notification server, chat |

### 2.7 Real vs simulated (must appear in the README)
Real: all UI and logic, local persistence, Firebase mode (auth, Firestore, rules, functions) when configured. Simulated: payments and payouts, welcome bonus (demo credits), SMS in mock mode (fixed code), AI when no key is configured (a rule-based mock).

---

## 3. Architecture and stack

| Concern | Choice |
|---|---|
| Framework | Flutter (current stable), Dart with sound null safety, Material 3 with a fully custom theme |
| State management | `flutter_riverpod` |
| Navigation | `go_router` (deep links, redirects for auth and demo) |
| Backend (optional mode) | Firebase: Auth (phone), Cloud Firestore, Cloud Functions (TypeScript), App Check (Play Integrity) |
| Mock mode (default) | In-memory repositories seeded from `assets/seed/`, persisted with `shared_preferences` (JSON) |
| Charts | `fl_chart` |
| QR code | `qr_flutter` |
| Share, clipboard | `share_plus`, Flutter `Clipboard` |
| Secure storage | `flutter_secure_storage` |
| Fonts | Inter bundled in `assets/fonts` (OFL licence); Urdu: Noto Naskh Arabic or Noto Nastaliq Urdu |
| Localisation | `flutter_localizations` + ARB (`en`, `ur`) |
| Testing | `flutter_test`, `mocktail`, `integration_test`; Firebase emulators for rules and functions tests |
| CI | GitHub Actions: analyze, test, build debug APK artifact |

### 3.1 Backend switch
`--dart-define=BACKEND=mock|firebase` (default `mock`). All data access goes through abstract repositories so that screens never know which backend is active.

```text
lib/
  main.dart
  app/                 router.dart, app.dart, providers.dart
  core/
    theme/             colors.dart, typography.dart, spacing.dart, theme.dart
    constants/         economy.dart, limits.dart
    security/          input_validators.dart, csv_safe.dart, device_id.dart
    widgets/           buttons, cards, tags, chips, toggle, text_field, bottom_bar, top_bar, empty_state, error_state, skeletons, toasts
    utils/
  data/
    models/            user, survey, question, response, ledger_entry, template, share_link, flag
    repositories/      abstract: auth, survey, response, wallet, template, share, ai
                       mock/: *_mock.dart      firebase/: *_firebase.dart
  features/
    onboarding/  auth/  home/  my_surveys/  create/ (choose_method, ai_generate, ai_draft, manual_builder, add_question, templates, review_publish, share)
    responses/ (responses_flagged, flagged_tab, results_summary)
    respondent/ (survey_list, survey_detail, fill_survey, confirmation, rejected)
    profile/ (profile, settings, what_we_check, payout, edit_profile, help, terms)
  l10n/                app_en.arb, app_ur.arb
functions/             TypeScript Cloud Functions + tests
firebase/              firestore.rules, firestore.indexes.json
assets/                fonts/, seed/, illustrations/
test/  integration_test/
docs/                  RAAY_AGENT_BRIEF.md, DECISIONS.md, ARCHITECTURE.md, SECURITY.md, screenshots/
.github/workflows/     ci.yml
```

---

## 4. Theme: "Indigo Calm" (calm, professional, minimal, modern)

Design intent: lots of white space, white cards on a soft lavender background, one strong accent (indigo), soft shadows, tinted status pills, one gradient hero card per key screen.

### 4.1 Colours (define once in `colors.dart`; never hard-code hex elsewhere)
| Token | Hex | Use |
|---|---|---|
| `primary` | `#4F46E5` | Primary buttons, links, selected items, progress |
| `primaryPressed` | `#4338CA` | Pressed state, info tag text |
| `gradientEnd` | `#7C3AED` | Hero gradient end (indigo to violet), one card per screen |
| `ink` | `#1E1B4B` | Titles and body text |
| `muted` | `#6B6A85` | Secondary text |
| `background` | `#F3F2FF` | Screen background (Lavender Mist) |
| `surface` | `#FFFFFF` | Cards, inputs |
| `border` | `#E8E8F0` | Borders and dividers |
| `success` / tint / text | `#10B981` / `#D1FAE5` / `#065F46` | Accepted, ticks, credits |
| `flag` / tint / text | `#F59E0B` / `#FEF3C7` / `#92400E` | Flagged, warnings |
| `error` / tint / text | `#EF4444` / `#FEE2E2` / `#991B1B` | Rejected, errors |
| `info` tint / text | `#EEF0FF` / `#4338CA` | Selected, Exchange tag |
| `disabled` fill / text | `#ECECF3` / `#A3A2BA` | Disabled controls |
| `aurora` gradient | `#EEF0FF` to `#FBF7FF` (top to bottom) | Onboarding and Home background accent |

Contrast rules: body text must be at least 4.5:1 (ink on background is about 14:1). Never put white text on success or flag colours; use `ink` or the dark tint text colours.

### 4.2 Typography (Inter)
Title 24 Bold · Heading 18 SemiBold · Body 16 Regular · Button label 16 SemiBold · Label 14 Regular (muted) · Tag/caption 12 Medium · Wordmark "RAAY" 20 Bold. Respect system text scale up to 200 percent without clipping.

### 4.3 Shape, spacing, depth
- 8 px grid: 8 / 16 / 24 / 32. Screen side margin 16. Card padding 16. Gap between cards 16. Section gap 24.
- Radius: cards 16, buttons 14, tags full pill, inputs 12.
- Card shadow: offset (0,4), blur 16, `ink` at 8 percent. Primary button shadow: (0,6), blur 16, `primary` at 25 percent. Border 1 px `border`.
- Tap targets at least 48 × 48 dp. Primary CTA height 52, other buttons 48.

### 4.4 Components (all in `core/widgets`, each with all states)
- **Button**: primary (indigo fill, white text), secondary (white, 1 px `border`, ink text), text link (indigo), disabled, pressed (`primaryPressed`, 100 ms), loading (spinner, keeps width).
- **Tag/pill**: Live, Flagged, Rejected, Accepted, Pending, Exchange, Paid (tint background, dark text).
- **Chip**: selected (info tint, indigo text) and unselected (white, border).
- **Card**: white, 16 radius, soft shadow. **Hero card**: indigo-to-violet gradient, white text.
- **Text field**: white, 12 radius, border, helper and error text under the field. **Toggle**, **radio card**, **stepper**, **progress bar** (rounded).
- **Bottom bar** (5 items): Home, Surveys, Create, Flagged, Profile. Selected item sits on an info-tint pill with a bold label. Icons: Material Symbols Outlined (`home`, `list_alt`, `add_circle`, `flag`, `person`).
- **Top bar**: back arrow (uses router pop), centred title. **Empty state**, **error state** (plain-language message and Retry), **skeleton loaders**, **snackbar/toast**, **bottom sheet**, **dialog**.

### 4.5 Motion
Forward navigation: slide in from right 300 ms ease-out. Back: reverse. Bottom-bar tabs: instant (no animation). Return to Home after publish/save: fade 200 ms. Pressed feedback 100 ms. Onboarding slides: animated page transition 300 ms. Respect "remove animations" system setting.

---

## 5. HCI principles (requirements the agent must implement and test)

### 5.1 Nielsen's 10 heuristics, as concrete rules
1. **Visibility of system status**: progress bars ("87 / 150 responses", "Question 3 of 10"); "+8 credits pending"; loading skeletons; AI generating state; offline banner.
2. **Match the real world**: plain words (Credits, Flagged, Exchange, Paid); PKR for money; Urdu option.
3. **User control and freedom**: back on every sub-screen; Save and exit; Undo snackbar after deleting a question; Accept, Reject, Re-prompt on AI drafts; Appeal on rejection; confirm before irreversible actions (publish, close survey, revoke link).
4. **Consistency and standards**: one component library; same bottom bar on main screens; same button hierarchy (one primary per screen); platform conventions for back and sharing.
5. **Error prevention**: attention checks; warn "You need N more credits" before publishing; required-field validation; disable Publish until valid; unique phone per account; passcode strength hint.
6. **Recognition rather than recall**: labelled question-type chips; visible tags; recent and recommended surveys; icons always paired with labels.
7. **Flexibility and efficiency**: templates, AI draft, duplicate survey, quick actions on Home.
8. **Aesthetic and minimalist design**: one primary action per screen, generous white space, no decorative clutter.
9. **Help users recover from errors**: messages say what happened and what to do ("We could not send the code. Check your number and try again."); never show stack traces.
10. **Help and documentation**: "What we check" page, Help and support, inline hints, consent text in plain language.

### 5.2 Other laws and guidelines
- **Fitts's law**: large targets, main actions reachable by thumb at the bottom.
- **Hick's law**: at most two choices at decision points (Choose method), progressive disclosure for advanced options.
- **Gestalt**: group related content in cards; consistent spacing shows relationships.
- **Accessibility (WCAG 2.2 AA targets)**: contrast 4.5:1, 48 dp targets, TalkBack labels (`Semantics`) for every icon-only control, focus order follows reading order, status never conveyed by colour alone (tags always contain text), supports system text scaling, no content that flashes.
- **Feedback**: every tap responds within 100 ms (pressed state, spinner or toast).
- **Error states and empty states are designed, not left blank.**

### 5.3 Per-screen UX checklist (apply to every screen before marking it done)
One primary action · loading, empty and error states · back works · targets 48 dp · text scales to 200 percent · semantics labels · plain-language errors · destructive actions confirmed or undoable · no hard-coded strings or colours.

---

## 6. Screens

Screen IDs follow the Figma prototype (01 to 19) plus new screens 20 to 22 and utility screens U1 to U7. Routes use `go_router`.

### 6.0 Global patterns
- **Shell**: screens 03, 04, 08, 15, 19 show the bottom bar. All others are full-screen with a back arrow.
- **States**: every data-driven screen implements `loading` (skeleton), `empty` (illustration and next step), `error` (message and Retry), `offline` (banner "You're offline. Showing saved data.").
- **Demo account**: banner "Demo account · Sign up to get Rs 100 demo credit". Actions needing a real account (publish, submit a response, withdraw) open a bottom sheet "Sign up to continue" with a primary button "Sign up".
- **Overlays (not screens)**: price breakdown sheet, survey preview sheet, consent sheet, appeal dialog, "link copied" toast, export toast, confirm dialogs.

### 6.1 Route map
| ID | Screen | Route | Bottom bar |
|---|---|---|---|
| 01 | Onboarding | `/onboarding` | no |
| 02 | Phone OTP | `/auth/otp` | no |
| 03 | Home | `/home` | Home |
| 04 | My surveys / empty state | `/my-surveys` | Home |
| 05 | Create: choose method | `/create` | no |
| 16 | AI generate | `/create/ai` | no |
| 06 | AI draft review | `/create/ai/draft` | no |
| 17 | Manual builder | `/create/manual` | no |
| 18 | Add / edit question | `/create/manual/question` | no |
| 22 | Templates | `/create/templates` | no |
| 07 | Review and publish | `/create/review` | no |
| 21 | Share survey | `/surveys/:id/share` | no |
| 08 | Survey list | `/surveys` | Surveys |
| 09 | Survey detail | `/surveys/:id` | no |
| 10 | Fill survey | `/surveys/:id/answer` | no |
| 11 | Confirmation | `/surveys/:id/done` | no |
| 12 | Responses and flagged list | `/surveys/:id/responses` | no |
| 20 | Results summary | `/surveys/:id/results` | no |
| 19 | Flagged tab | `/flagged` | Flagged |
| 13 | Rejected response | `/responses/:rid/rejected` | no |
| 15 | Profile | `/profile` | Profile |
| 14 | Settings | `/settings` | no |
| U1 | What we check | `/settings/privacy` | no |
| U2 | Payout method | `/settings/payout` | no |
| U3 | Edit profile | `/profile/edit` | no |
| U4 | Withdraw (sheet) | modal | n/a |
| U5 | Help and support | `/settings/help` | no |
| U6 | Terms | `/settings/terms` | no |

Create-flow navigation: 05 → (AI) 16 → 06 → 07, or (Manual) 17 ⇄ 18, and 17 ← 22 (template), 17 → 07. 07 Publish → 21 Share.

### 6.2 Screen specifications

**01 Onboarding.** Wordmark "RAAY". Hero area (about 300 px) with indigo/lavender gradient and stacked illustration cards drawn with widgets (stars card, progress card, "Verified" tick card). Three swipeable slides with dots (active dot is a wider pill): (1) "Create surveys in minutes" / "Build manually or let AI draft your questions."; (2) "Reach genuine people" / "Every response is checked for quality."; (3) "Earn as you answer" / "Collect credits and spend them on your own survey." Pill with gift icon: "Rs 100 welcome bonus" (demo credit). Buttons: primary **Sign up** (52 high), secondary **Try demo account** with caption "Explore with sample surveys, no sign-up", text link **I already have an account**. No Skip button. Tapping the dots or swiping changes the slide. Navigation: Sign up → 02; Try demo → 03 (demo mode); existing account → 02 in "login" mode.

**02 Phone OTP.** Back arrow. Title "Verify your phone". Text "We will send you a 6-digit code". Country box +92 and phone field (placeholder `3XX XXXXXXX`, validate Pakistani mobile format). Primary "Send code". Label "Enter the code" and six code boxes (auto-advance, paste support, numeric keyboard). Primary "Verify". "Resend code in 0:30" countdown. Dashed note: "One account per phone number. This keeps responses genuine." On first verification credit the demo welcome bonus once. Errors: invalid number, wrong code (remaining attempts), too many attempts (cool-down). New account → 04; returning user → 03.

**03 Home.** Header "Hi, {name}" and credits chip ("120 credits") → Profile. Hero card (gradient): "Your credits", large number, "Earn by answering", pill button "Answer surveys". "My survey" card: title, tag Live, progress bar and "87 / 150 responses", amber pill "6 flagged" → 12. Two buttons: primary "Create survey" → 05, secondary "Answer surveys" → 08. "Your stats": earned, answered, reputation. "Recommended for you": two survey rows with tag and "time · reward" → 09. Banner when a response was rejected: "A response was rejected. See why" → 13. Demo banner if demo.

**04 My surveys / empty state.** Title "My surveys". Tabs Live, Drafts, Closed. Empty state: illustration, "No surveys yet", "Create your first survey or answer surveys to earn credits.", primary "Create your first survey" → 05, link "Browse surveys" → 08. With data: survey cards (title, status tag, progress, closes info) → 12.

**05 Create: choose method.** Back arrow. Title "New survey", question "How do you want to create it?" Three stacked cards (large, one tap each): **Build manually** ("Write your own questions: dropdown, Likert, options, text", button "Start building") → 17; **Start from a template** ("Pick a ready-made survey and edit it", button "Browse templates") → 22; **Generate with AI** ("Describe your study and get a draft in seconds", button "Start with AI") → 16. Manual and AI must never appear on the same input screen.

**16 AI generate.** Back arrow. Title "Generate with AI". Field "Describe your study" (multi-line, 20 to 1000 characters, counter). "Target audience" (dropdown: University students, General public, Working professionals, Custom) and "Age range". "Responses needed" stepper (default 150, 10 to 1000). "Number of questions" (5 to 20, default 10). Primary "Generate draft". Hint: "AI creates a draft. You can edit it." Loading state: full-screen "Creating your draft…" with skeleton cards and Cancel. Errors: AI unavailable → offer the rule-based draft. Result → 06.

**06 AI draft review.** Back arrow. Title "AI draft", "10 questions · about 5 min", banner "AI-generated. Please check every question before publishing." Question cards: text, type tag (Choice, Rating 1-5, Attention check, Open text), **Edit** (→ 18 with the question loaded) and **X** (removes, with Undo snackbar). Link "+ Add question". Field "Ask AI to change: e.g. Make it shorter" with button **Re-prompt** (stays on screen, replaces the draft, keeps a history of one step back). Buttons **Reject** (discard draft, → 05) and **Accept** (→ 07). The draft must always contain at least one attention-check question.

**17 Manual builder.** Back arrow. Title "Build survey". Fields "Survey title" and "Audience". "Questions (n)" list of cards (text, type tag, Edit, X, drag handle to reorder). Dashed button "+ Add question" → 18. Menu: "Insert demographics block" (Appendix A), "Start from a template" → 22. Empty state: "No questions yet. Add one or start from a template." Buttons "Save draft" (→ 04 Drafts) and primary "Next: Publish" (disabled until at least 3 questions and a title) → 07. Auto-save draft every 5 seconds.

**18 Add / edit question.** Back arrow. Title "Add question" (or "Edit question"). "Question type" chips in a 2 × 2 grid: **Dropdown**, **Likert scale**, **Multiple choice**, **Open-ended** (Should: Rating stars, Yes/No, Checkbox). Field "Question text" (required, 3 to 200 characters). Type-specific area: Dropdown and Multiple choice show an editable option list (min 2, max 10) with "+ Add option" and per-option remove; Likert shows scale 1 to 5 with editable end labels (default "Strongly disagree" and "Strongly agree"); Open-ended shows a text-box preview and max length (default 500). Toggle "Required". Toggle "Attention check" (then pick the correct answer). Dashed box "Other types look like this" with tiny previews. Primary "Save question" → back to 17. Validation inline.

**22 Templates.** Back arrow. Title "Templates". Search field and category chips (All, Education, Business, Events, Research). Template cards: name, category tag, "8 questions · about 4 min", buttons **Preview** (bottom sheet listing the questions) and **Use template** (creates a draft with the questions, goes to 17, snackbar "Template loaded. Edit anything."). Content in Appendix A.

**07 Review and publish.** Back arrow. Title "Review and publish". Summary card: title, "10 questions · about 5 min", audience and responses, links **Preview survey** (sheet) and **Edit** (returns to 17 or 06). "How do you want to collect responses?" Two radio cards: **Exchange (earn credits)** shows "Cost: 150 credits · You have: 120 credits" and, if short, an amber message "You need 30 more credits" plus link "How to earn credits" and disables Publish; **Paid** shows the price quote "PKR ____" for the responses, "Based on: length · audience · deadline · quality level", link "See price breakdown" (sheet). "Close when": radio **Target reached** (default) or **On a date** (date picker); deadline dropdown (3, 7, 14 days). "Anonymous responses" switch. "Who can answer" is set on 21 after publishing. Primary **Publish survey** (confirm dialog). Success → 21 Share, and the survey appears on Home as Live. Demo accounts see the sign-up sheet.

**21 Share survey.** Back arrow (returns to Home after first publish). Title "Share your survey", survey title. Segmented "Who can answer": **RAAY community** (listed in the Surveys feed, default), **Anyone with the link** (not listed; needs the link or QR; respondent must be signed in), **Invite-only** (link plus passcode). Link field with **Copy** (snackbar "Link copied") and **Share** (system share sheet, includes WhatsApp). **QR code** card (generated from the link) with **Save QR** (PNG to share sheet) and **Share**. Invite-only: passcode field (6 to 12 characters, show/hide, strength hint; only a hash is stored). Optional expiry date. **Regenerate link** (confirm; old link stops working). Note: "Responses from shared links are quality-checked in the same way." Primary **Done** → 03.

**08 Survey list.** Title "Surveys for you". Search field. Chips All, Paid, Exchange, Short (under 5 min). Survey cards: title, researcher with star rating, "6 min · 8 credits" or "PKR 120", tag, **View** → 09. Pull to refresh. Empty state: "No surveys match your filters." Surveys the user owns or already answered are excluded.

**09 Survey detail.** Back arrow. Title. Researcher row (avatar initials, name, "★ 4.5 · 12 studies"), tag. Three info boxes: time, reward, questions. "About this survey" (description). Eligibility row: tick "You are eligible: university student, 18-25", or a clear "Not eligible" message with the reason and the disabled button (Should). Dashed note: "Quality check: Your answers and device are checked so only genuine responses are counted." Primary **Start survey** → consent sheet (first time) → 10.

**10 Fill survey.** Top: "Question 3 of 10" and link "Save & exit". Rounded progress bar. One question per screen: radio cards (choice), dropdown, Likert row, text area. Attention-check questions look like normal questions. Buttons **Back** (secondary) and **Next** (primary; disabled until a required question is answered; last question reads **Submit**). Draft answers autosave locally; closing the app resumes where the user left. Record per-question timestamps (for speed checks). Submit → 11.

**11 Confirmation.** Large check circle (success tint). "Response submitted!" "Your answers are under quality check". Box "+ 8 credits pending" with "Added after the check". Buttons **Back to home** → 03 and **Answer another survey** → 08.

**12 Responses and flagged list.** Back arrow. Title = survey name. Stat boxes Accepted, Pending, Flagged. Chips All, Flagged (selected when opened from a flag). Flagged rows: id (#0151), flag reason chips (see 7.4), time taken, and buttons **Reject** and **Approve**; Approve/Reject ask for confirmation, record the decision, and update credits and reputation on the server side. Appeals appear as "Appealed" rows. Buttons **View results** → 20, **Share** → 21, **Export CSV**, **Close survey** (confirm) → 03. Closing releases unspent credits only according to the rules in 7.2.

**20 Results summary.** Back arrow. Title "Results". Header: "{accepted} accepted responses · {completion}% complete" and the survey title. Filter chips "Accepted" (default), "Include pending". Quality card: small donut chart (accepted, pending, flagged, rejected). Per-question cards: **Choice, dropdown, yes/no** → horizontal bar chart with count and percent; **Likert/rating** → average, distribution bars; **Open text** → "Common themes" chips (top keywords or AI themes), three sample answers, "View all answers" list. Buttons **Export CSV** (injection-safe, section 8) and **Back to responses**. Charts have text alternatives (semantics) and a "table view" toggle for accessibility. Empty state: "No accepted responses yet."

**19 Flagged tab.** Title "Flagged responses". Summary card "Flagged in all my surveys: 9 · in 2 of 3 surveys". Chips All, Needs review (default), Resolved. Survey cards: name, "6 flagged of 150", reason summary ("Too fast 3 · Duplicate device 2 · Attention 1"), button **Review** → 12 (Flagged filter on). All-clear card shows a tick.

**13 Rejected response.** Large "!" circle (error tint). "Response rejected". "Reason: attention check failed" (reason from the server). Box "No credit was added. Reputation: 4.6 → 4.5". "Think this is a mistake?" Primary **Appeal** (dialog with a reason of up to 280 characters, then "Appeal sent") and secondary **OK**. Reached from the Home banner and Profile → Reputation card.

**15 Profile.** Title "Profile", link "Settings" → 14. Avatar initials, name, tick "Phone verified" (masked number). Card "Reputation 4.6 / 5 · Level: Trusted" → rejected history. Card "Credits: 120 · Wallet: PKR 0" with **Withdraw** (U4 sheet: amount, method, demo payout; ledger entry "Demo payout requested"). Stats: answered, created, accepted rate. **Edit profile** → U3. "Recent activity" ledger list (credits earned, spent, pending).

**14 Settings.** Rows: Language (English / اردو), Notifications (toggle), **Privacy: what we check** → U1, **Payout method** → U2, **Help & support** → U5, **Terms of use** → U6, App version. Button **Log out** (confirm) → 01. "Delete my account" (confirm, removes data per section 9).

**U1 What we check.** Plain-language list: one account per verified phone; one response per account per survey; device check (hashed, never your identity); answer time and attention checks; same-answer patterns; AI review of written answers; a person (the researcher) decides on every flag; you can appeal.
**U2 Payout method.** Radio: Easypaisa, JazzCash, Bank account. Account number field with Pakistani mobile or IBAN validation; stored masked. "Demo only: no real money moves."
**U3 Edit profile.** Display name, language. **U5 Help.** FAQ accordion. **U6 Terms.** Static text including privacy summary and the demo disclaimer.

---

## 7. Domain rules

### 7.1 Data model (Firestore collections; mirrored by mock repositories)
```text
users/{uid}            displayName, language, role flags, phoneVerified, isDemo(false), createdAt, notificationsOn
publicProfiles/{uid}   displayName(initials), reputation, level, studiesCount, acceptedRate    (readable by signed-in users)
wallets/{uid}          credits, creditsPending, walletPkr(demo)                                 (server-written)
ledger/{id}            uid, type(earn|spend|pending|release|bonus|payout), amount, refId, createdAt  (server-written)
surveys/{id}           ownerId, title, description, audience{group,ageMin,ageMax}, targetResponses, estimatedMinutes,
                       mode(exchange|paid), quote{pkr,breakdown}, status(draft|live|closed), closeRule(target|date), closesAt,
                       anonymous, access(community|link|invite), questions[], createdAt, publishedAt
questions (embedded)   id, type(dropdown|likert|single_choice|multi_choice|open_text|rating|yes_no), text, options[], scaleLabels{min,max},
                       required, isAttentionCheck, correctAnswer, maxLength, order
responses/{id}         surveyId, respondentId, answers[{questionId, value, answeredAtMs}], durationMs, deviceHash, ipHash, status(pending|accepted|flagged|rejected|appealed),
                       flags[{code, detail}], decision{by, at, note}, appeal{reason, at}, createdAt   (server-written)
shares/{shareId}       surveyId, token(random), access, passcodeHash, expiresAt, revoked
templates (assets)     id, name, category, minutes, questions[]   (local JSON seed; optional Firestore collection later)
```

### 7.2 Economy constants (`core/constants/economy.dart`, all in one file, documented)
```dart
const welcomeBonusDemoCredits = 100;       // shown as "Rs 100 welcome bonus (demo)"
double rewardCredits(int minutes) => (1.25 * minutes).roundToDouble().clamp(2, 40); // 6 min -> 8
int publishCostExchange(int targetResponses) => targetResponses;                    // 1 credit per requested response
const minWithdrawPkr = 500;                // demo
const maxTargetResponses = 1000;
```
Rules: publishing an Exchange survey deducts `publishCostExchange` credits atomically; a response earns `rewardCredits` as **pending**, converted to available when accepted, cancelled when rejected; unspent exchange credits for unmet responses are refunded in proportion when a survey closes early. All changes are ledger entries written by the server (or the mock repository in mock mode), never by UI code.

### 7.3 Paid price quote (deterministic, shown with a breakdown; simulated)
```text
perResponse = 12 PKR × estimatedMinutes × audienceMultiplier × urgencyMultiplier × qualityMultiplier
audienceMultiplier: university students 1.0 · general public 1.2 · working professionals 1.6 · custom/niche 2.0
urgencyMultiplier:  >7 days 1.0 · 3 to 7 days 1.15 · <3 days 1.35
qualityMultiplier:  standard 1.0 · strict (extra attention checks plus manual review) 1.2
total = perResponse × targetResponses × 1.10 (platform fee)   // round up to nearest 10 PKR
```

### 7.4 Quality checks (run on the server on submit; pure functions with unit tests)
A response may receive several flags. **Any flag sets status to `flagged`; no flag ever rejects automatically.** The researcher decides. No flag: `accepted` after the check completes.

| Code | Rule | Researcher-facing text |
|---|---|---|
| `TOO_FAST` | `durationMs < 0.30 × (estimatedMinutes × 60000)` | "Too fast (40 s)" |
| `ATTENTION_FAIL` | wrong answer to any attention-check question | "Failed attention check" |
| `STRAIGHT_LINING` | same choice index on 5 or more consecutive scale/choice questions (longest-run rule) | "Same answer repeated" |
| `DUPLICATE_DEVICE` | another account answered the same survey from the same `deviceHash` | "Same device as #0158" |
| `DUPLICATE_TEXT` | normalised open-text answer identical to another response, or gibberish (very short or repeated characters) | "Repeated or empty text" |
| `INCONSISTENT` | researcher-defined consistency pair contradicted (Should) | "Answers contradict" |
| `OFF_TOPIC` | AI relevance score of open text below 0.4 (Should) | "Text may be off-topic" |
| `NETWORK_SIGNAL` | more than 10 responses from the same `ipHash` within an hour; **warning only**, shown but never used alone | "Unusual network activity" |

Hard blocks at submit (not flags): one response per account per survey; survey must be `live`; respondent must not be the owner; account must be phone-verified; reject malformed payloads.

### 7.5 Reputation and levels
Start 4.0. Accepted response +0.02, rejected (after researcher decision) −0.10, upheld appeal restores the penalty. Clamp 1.0 to 5.0. Levels: **Newcomer** (under 10 accepted), **Regular** (10 or more), **Trusted** (30 or more and reputation 4.5 or more).

### 7.6 Lifecycle and auto-close
`draft → live → closed`. A scheduled function closes surveys when `closeRule == target` and accepted responses reach the target, or when `closesAt` passes. Closing sets pending-unreviewed flagged responses to "needs review", keeps them reviewable for 14 days, and refunds unspent credits.

### 7.7 Share links
Token: 128 bits from a secure random generator, base64url. Link format: `{BASE_URL}/s/{token}` with `BASE_URL` configurable (default custom scheme `raay://s/{token}`; Android App Links need a domain, so they are optional). The link opens the survey inside the app via deep link; signed-out users are sent to sign-in first and then continue. `invite` access requires the passcode (hashed with a slow hash on the server; max 5 attempts, then 15-minute lock). Regenerating revokes the old token. Share links never expose owner identity or other responses.

### 7.8 AI services (behind `AiRepository`)
- **Mock (default):** a deterministic generator that builds a draft from keywords, the audience and the number of questions, always including one attention check and mixed question types.
- **Real (optional):** a Cloud Function `generateSurveyDraft` calls the Gemini API. The API key lives only as a Functions secret; the model name is an environment variable. The function must use a strict JSON schema for output, validate and sanitise it, cap length, and rate-limit per user (for example 10 requests per day).
- **Prompt-injection defence:** user text is data, never instructions; the system prompt states this; output is parsed as JSON only; unknown fields are dropped; nothing the AI returns can trigger an action.
- `reviewOpenText` (Should): returns a relevance score and short reason; used only to add the `OFF_TOPIC` flag.

---

## 8. Security requirements (OWASP MASVS-aligned)

**8.1 Authentication and sessions**
- Phone OTP only. Firebase Auth in Firebase mode; fixed demo code `123456` in mock mode and **never** in a Firebase build.
- Session tokens kept by the SDK or in `flutter_secure_storage`. Log out clears secure storage and local caches.
- OTP: 6 digits, 60-second resend, lock after 5 wrong attempts.

**8.2 Authorisation (server is the authority)**
- Clients can **never** write credits, wallets, ledger, response status, flags, reputation, decisions or share tokens. These are written only by Cloud Functions (or the mock repository in mock mode, behind the same interface).
- Cloud Functions verify `auth` and ownership on every call, enforce App Check, validate payloads against schemas, and are idempotent.
- Firestore rules: default deny; users read only their own user, wallet and ledger; surveys are readable when `live` or owned; responses are readable by the respondent and the survey owner; **no client writes** to responses. See Appendix C for an illustrative rule set. Rules must be covered by emulator tests.

**8.3 Data storage on the device**
- No sensitive data in `shared_preferences` in Firebase mode (use secure storage). Mock-mode data is demo data only.
- `android:allowBackup="false"`; no tokens in logs; no PII in crash reports.
- Clear the answer drafts after submit.

**8.4 Network**
- HTTPS only (`usesCleartextTraffic="false"`, network security config). Optional certificate pinning is out of scope; document the decision.
- All backend calls through Firebase SDKs or callable functions; validate responses and handle timeouts.

**8.5 Input and output handling**
- Validate and length-limit every field (title 3 to 120, description up to 1000, question text 3 to 200, option text 1 to 80, open answer up to 500, passcode 6 to 12).
- Render user text as plain text only (no HTML, no markdown, no links auto-open).
- **CSV export:** neutralise formula injection by prefixing any cell that starts with `=`, `+`, `-` or `@` with a single quote; escape quotes and newlines.
- Deep links: validate the route and token format before use; ignore unknown links safely.

**8.6 Device and anti-abuse**
- `deviceHash` = HMAC-SHA256 (server pepper) of the Android ID received over TLS; the app and the database never store the raw ID. `ipHash` the same way. IP is a **soft signal** only (shared networks are common).
- App Check with Play Integrity in Firebase mode to reject tampered clients.
- Rate limits per user for OTP requests, AI calls, publishing and share-link creation (server-side).
- MAC addresses are not accessible on modern Android and must not be used.

**8.7 Build hardening**
- Release build: R8 minify and shrink, `--obfuscate --split-debug-info=build/symbols`, no debug logging, `debuggable=false`.
- Minimal manifest permissions: `INTERNET` only (no camera, contacts, location or storage). Only the intent filters needed for deep links, and `exported` set deliberately.
- Keystore and `key.properties` are gitignored. `google-services.json` and `.env` are gitignored; commit `*.example` files.

**8.8 Supply chain**
- Pin dependency versions (`pubspec.lock` committed); run `flutter pub outdated` and `npm audit` in CI; justify every package in `docs/ARCHITECTURE.md`; prefer well-maintained packages.

**8.9 Security tests (must exist)**
Unit tests for validators, CSV safety, flag rules, economy rules; rules-emulator tests proving a client cannot change credits, status or other users' data; functions tests for ownership and idempotency; a documented threat model in `docs/SECURITY.md` (assets, actors, abuse cases: fake accounts, duplicate responses, credit farming, link scraping, prompt injection, CSV injection, tampered APK).

---

## 9. Privacy and ethics
- **Data minimisation:** store only what the features need. Show phone numbers masked. Never show a respondent's phone number or real name to the researcher; show "Respondent #0147" and reputation level.
- **Consent:** before the first answer to each survey, show a consent sheet in plain language (what is collected: answers, time per question, a hashed device check; how it is used; the researcher's role). Require an explicit tick. Anonymous surveys state that answers are not linked to a profile for the researcher.
- **Control:** the user can export or delete their account and data from Settings (deletion removes personal data and anonymises responses).
- **Fairness:** no automatic penalty without human review; appeals available; explain reasons for rejection.
- **Research ethics notice** on the publish screen: "Do not collect sensitive personal data unless you have approval."
- No ads, no third-party trackers, no analytics SDKs.

---

## 10. Testing and quality gates
- `flutter analyze` with a strict `analysis_options.yaml` (recommended lints); zero warnings.
- Unit tests: pricing, economy, reputation, every flag rule (including edge cases), validators, CSV safety, share-token logic.
- Widget tests: each core component state; screens 05, 07, 10, 12, 20, 21.
- Integration test (mock mode): sign up → create with AI → accept → publish → share → answer as another user → flagged → approve → results → export.
- Accessibility checks: semantics present, contrast, text scale 2.0 does not break layouts.
- Target at least 70 percent line coverage on `core/` and `data/`.
- Performance: cold start under 3 seconds on a mid-range device; scrolling stays smooth; images and illustrations are vector or small.

---

## 11. Build, APK and CI
```bash
flutter pub get
flutter run --dart-define=BACKEND=mock                      # development
flutter build apk --release --dart-define=BACKEND=mock \
  --obfuscate --split-debug-info=build/symbols              # APK
# output: build/app/outputs/flutter-apk/app-release.apk
```
- For a portfolio APK, signing with a locally generated keystore (kept out of git) is fine; also produce a debug APK as a fallback. Provide `scripts/build_apk.sh`. Publish the APK in **GitHub Releases**, not in the repository.
- Set `applicationId` to the value the human gives (default `com.example.raay`), app name "RAAY", adaptive launcher icon in the brand indigo with a simple speech-bubble or quote-mark mark.
- CI (`.github/workflows/ci.yml`): checkout, Flutter setup, `pub get`, `analyze`, `test`, `build apk --debug`, upload artifact. No secrets required in mock mode.
- Firebase mode: `firebase deploy --only firestore:rules,functions` documented in the README, with emulator instructions.

---

## 12. GitHub portfolio deliverables
- `README.md`: hero image and a grid of screenshots; one-paragraph pitch; features; **What is real vs simulated**; architecture diagram (Mermaid); tech stack; setup in three commands (mock mode); Firebase setup; security summary; testing; limitations and roadmap; design process (paper prototype photos, Figma link, design system, testing findings) in `docs/design/`; credits and inspirations (ideas only: Formbricks, SurveyJS, LimeSurvey, OpnForm, ODK Collect, Jetsurvey) and the licences of any assets; licence file (human chooses, default MIT).
- `docs/`: `ARCHITECTURE.md`, `SECURITY.md` (threat model), `DECISIONS.md`, `screenshots/`.
- Clean history, Conventional Commits, one release tag `v1.0.0` with the APK attached.
- Issue templates and a short CONTRIBUTING (optional).

---

## 13. Milestones and definition of done

| # | Milestone | Done when |
|---|---|---|
| 0 | Project setup | Repo scaffold, lints, CI, theme tokens, fonts, router skeleton, localisation, `AGENTS.md`, `.gitignore`, `.env.example` |
| 1 | Design system | All core components with states, a debug "gallery" screen, widget tests, contrast checked |
| 2 | Data layer (mock) | Models, abstract repositories, mock implementations, seed data, economy, pricing, unit tests |
| 3 | Entry flow | 01, 02, 03, 04, demo mode, welcome bonus, bottom shell |
| 4 | Create flows | 05, 16, 06, 17, 18, 22, 07, plus drafts and auto-save |
| 5 | Respondent flows | 08, 09, consent sheet, 10, 11, local draft resume |
| 6 | Quality and review | Flag rules, 12, 19, 13, appeal, reputation, ledger updates |
| 7 | Results and sharing | 20 (charts, CSV), 21 (link, QR, passcode), auto-close |
| 8 | Profile and settings | 15, 14, U1 to U6, language switch (English and Urdu), delete account |
| 9 | Firebase mode | Auth, Firestore repositories, rules, Cloud Functions, App Check, emulator tests |
| 10 | Hardening and release | Security review against section 8, accessibility pass, performance, README, screenshots, APK, v1.0.0 |

Definition of done for every milestone: analyze clean, tests green, the feature runs on an emulator, screens meet the UX checklist (5.3), no secrets, commit made.

**Core acceptance scenario (must pass at the end):**
1. Open the app, swipe the onboarding slides, tap Try demo account, browse, then sign up with the mock OTP.
2. Create a survey with AI, edit one question, accept, choose Exchange, publish, see the share screen, copy the link, view the QR.
3. Create a second survey from a template, edit it, publish.
4. Switch to a respondent, answer a survey in under 20 seconds (this must be flagged as too fast), answer another carefully (accepted).
5. As the researcher, open Flagged, review, approve one and reject one. Check ledger and reputation updates.
6. Open Results, see charts, export CSV and confirm formula injection is neutralised.
7. Rejected respondent appeals, sees the confirmation.
8. Settings: change language to Urdu and back, open "What we check", log out.

---

## 14. Assumptions and questions
Assumptions (record in `docs/DECISIONS.md`): Flutter is used so one codebase builds the APK quickly; mock mode is the default so the app always runs; payments, welcome bonus and payouts are demo only; share links open only inside the installed app; no web respondent pages; AI uses a mock unless an API key is configured.
Questions for the human (ask once, at Milestone 0): the `applicationId`; whether to enable Firebase mode now; the licence for the repo; the Gemini API key (only if real AI is wanted).

---

## Appendix A: Template content (seed `assets/seed/templates.json`)
Question format: `type | text | options`. Add one `attention check` question to every template (for example "To show you are reading, select 'Agree'").

1. **Online learning feedback** (Education, 8 questions)
   - dropdown | Which year are you in? | First, Second, Third, Fourth, Postgraduate
   - single_choice | How often do you join online classes? | Daily, Weekly, Rarely, Never
   - likert | Online classes are easy to follow. | 1 to 5
   - likert | I can ask questions when I need to. | 1 to 5
   - single_choice | Which device do you mostly use? | Phone, Laptop, Tablet
   - multi_choice | Which problems do you face? | Internet, Audio, Platform, Time, None
   - attention | Select "Agree" to show you are reading. | Agree, Disagree
   - open_text | What one change would improve your online learning?
2. **Campus services satisfaction** (Education, 7): rating of library, cafeteria, Wi-Fi, transport (each 1 to 5), single choice for the most important service, one open text for suggestions, one attention check.
3. **Study habits and time use** (Education, 7): hours studied per day (dropdown), study place (single choice), phone distraction frequency (likert), sleep hours (dropdown ranges), use of study aids (multi choice), one open text, one attention check.
4. **App usability feedback** (Research, 8): six likert statements in your own words about ease of use, clarity, speed, confidence, consistency and wanting to use it again; one open text "What confused you?"; one attention check.
5. **Customer satisfaction** (Business, 7): overall rating (stars), recommend score 0 to 10, single choice for what you liked most, likert for value for money, likert for staff or support, open text "How can we improve?", one attention check.
6. **Event feedback** (Events, 7): overall rating, would you attend again (yes/no), best part (single choice), likert for organisation, likert for venue, open text, one attention check.
7. **Demographics block** (insertable, 5): age group (dropdown), gender (single choice, optional, includes "Prefer not to say"), city (dropdown or text), education level (dropdown), occupation (dropdown). Mark every item optional and show the ethics notice.

## Appendix B: Seed and demo data
- Current user: **Ayesha Raza**, 120 credits, reputation 4.6 (Trusted), 14 answered, 2 created, 96 percent accepted.
- Her live survey **Online learning survey**: 150 target, 87 accepted, 20 pending, 6 flagged (`#0151 too fast 40 s`, `#0158 failed attention check`, `#0163 same device as #0158`), Exchange mode. A second survey **Sleep and study** with 3 flagged of 80, and **Online shopping** with 0 flagged of 40.
- Community surveys: **Campus food habits** (Bilal A., 4.5, 6 min, 8 credits, Exchange, 12 questions), **Online shopping in Pakistan** (Sana K., 4.8, 8 min, PKR 120, Paid), **Sleep and study** (Hamza R., 4.2, 4 min, 5 credits, Exchange).
- Include 150 seeded responses for the live survey with realistic variety so charts look meaningful (choice distributions, Likert spread, 30 open-text answers).
- One rejected response for the current user to drive screen 13.

## Appendix C: Firestore rules sketch and function list (illustrative; write and test the real versions)
```text
rules_version = '2';
service cloud.firestore {
  match /databases/{db}/documents {
    function signedIn() { return request.auth != null; }
    match /users/{uid} {
      allow read: if signedIn() && request.auth.uid == uid;
      allow update: if signedIn() && request.auth.uid == uid
        && request.resource.data.diff(resource.data).affectedKeys().hasOnly(['displayName','language','notificationsOn']);
    }
    match /publicProfiles/{uid} { allow read: if signedIn(); allow write: if false; }
    match /wallets/{uid}  { allow read: if signedIn() && request.auth.uid == uid; allow write: if false; }
    match /ledger/{id}    { allow read: if signedIn() && resource.data.uid == request.auth.uid; allow write: if false; }
    match /surveys/{id} {
      allow read: if signedIn() && (resource.data.ownerId == request.auth.uid || resource.data.status == 'live');
      allow create: if signedIn() && request.resource.data.ownerId == request.auth.uid && request.resource.data.status == 'draft';
      allow update: if signedIn() && resource.data.ownerId == request.auth.uid && resource.data.status == 'draft';
      allow delete: if false;
    }
    match /responses/{id} {
      allow read: if signedIn() && (resource.data.respondentId == request.auth.uid
        || get(/databases/$(db)/documents/surveys/$(resource.data.surveyId)).data.ownerId == request.auth.uid);
      allow write: if false;   // Cloud Functions only
    }
    match /shares/{id} { allow read, write: if false; }  // resolved through a function
  }
}
```
Cloud Functions (TypeScript, callable, App Check enforced, schema-validated, idempotent):
`redeemWelcomeBonus`, `quoteSurveyPrice`, `publishSurvey`, `submitResponse` (hard blocks, flag rules, ledger), `reviewResponse` (owner approve or reject, ledger, reputation), `appealResponse`, `createShareLink`, `resolveShareLink`, `revokeShareLink`, `generateSurveyDraft`, `reviewOpenText`, `closeExpiredSurveys` (scheduled), `requestPayout` (demo), `deleteMyAccount`.

---

*End of brief. When in doubt: simplest secure option, document it, keep building.*
