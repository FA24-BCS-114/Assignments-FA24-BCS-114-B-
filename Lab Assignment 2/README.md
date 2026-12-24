# VaultID 114 — Supabase Email Authentication & Identity Vault

**Course:** CSC303 — Mobile Application Development  
**Assignment:** Lab Assignment 2 (CLO-3)  
**Student:** Harry (`FA24-BCS-114`, Section B)  
**Package:** `vault_id_114` (`pk.edu.comsats.fa24bcs114.vault_id_114`)

---

## Overview

**VaultID 114** is a minimalist private-banking fintech Flutter application implementing a complete, production-ready **Email-Based Registration, Verification, Login, Password Recovery, and Profile Management** workflow backed by **Supabase Authentication (PKCE)** and Postgres **Row Level Security (RLS)**.

### Key Features
- **Animated Splash & Session Bootstrap** — Geometric Vault Shield crest with rotating soft-cyan security ring (`CustomPainter`). Automatically validates persisted Supabase sessions while honoring the user's **Remember Session** preference.
- **3-Slide Interactive Onboarding** — Custom fintech vector illustrations introducing zero-trust email auth, verification, and RLS-protected profiles.
- **Full Registration Flow** — Optional Full Name, Email, Password, Confirm Password, visibility toggles, real-time **4-segment animated Password Strength Meter** with live 4-rule security checklist, interactive **Terms of Service & Privacy Policy** modal, and friendly duplicate-email detection.
- **Email Confirmation Screen** — Displays the registered email, step-by-step confirmation instructions, **60-second resend cooldown timer** (`auth.resend(type: OtpType.signup)`), live verification status check, and seamless transition to Sign In.
- **Secure Sign In & Recovery** — Email/Password login (`signInWithPassword`), **Remember Session** toggle persisted in `SharedPreferences`, unconfirmed-email recovery shortcut, and **Forgot Password** flow (`resetPasswordForEmail`).
- **Route-Guarded Home Dashboard** — Strictly blocks unauthenticated access (instant redirect to Login). Displays personalized welcome hero card, email, **Supabase User ID** with 1-tap Copy to Clipboard, account creation timestamp, verification status badge, session security summary, top security status pill, and confirmed Logout dialog.
- **Profile & Security Tab** — Bottom navigation switching between Home Dashboard and Profile & Security. Displays full Supabase account metadata and lets users update Full Name, Display Title, and Phone via `auth.updateUser` + `public.profiles` upsert.
- **Zero Hardcoded Secrets** — Reads `SUPABASE_URL` and `SUPABASE_ANON_KEY` via `--dart-define` (or `--dart-define-from-file=supabase_config.json`) AND provides an optional in-app runtime connection dialog saved locally via `SharedPreferences`.

---

## Clean Architecture (`lib/`)

```text
lib/
├── main.dart
├── app/
│   ├── vault_id_app.dart              # MaterialApp + centralized auth route guards
│   └── vault_routes.dart              # Named route constants
├── core/
│   ├── config/
│   │   └── supabase_config.dart       # --dart-define + local runtime connection manager
│   ├── theme/
│   │   └── vault_theme.dart           # Deep Navy / Electric Blue / Soft Cyan design system
│   ├── utils/
│   │   └── auth_validators.dart       # Email, password strength, confirm password, profile validators
│   └── widgets/
│       ├── password_strength_meter.dart
│       ├── supabase_config_banner.dart
│       ├── vault_logo_painter.dart    # CustomPainter Vault Crest & onboarding illustrations
│       ├── vault_primary_button.dart
│       ├── vault_snackbar.dart
│       └── vault_text_field.dart
└── features/
    ├── auth/
    │   ├── data/repositories/
    │   │   └── supabase_auth_repository.dart
    │   ├── domain/
    │   │   ├── entities/vault_user.dart
    │   │   └── repositories/auth_repository.dart
    │   └── presentation/
    │       ├── providers/auth_providers.dart
    │       └── screens/
    │           ├── splash_screen.dart
    │           ├── onboarding_screen.dart
    │           ├── register_screen.dart
    │           ├── email_confirmation_screen.dart
    │           ├── login_screen.dart
    │           └── forgot_password_screen.dart
    ├── dashboard/presentation/screens/
    │   └── home_dashboard_screen.dart
    └── profile/presentation/screens/
        └── profile_screen.dart
```

---

## Supabase Backend Setup

1. Create a free project at [supabase.com](https://supabase.com).
2. Open **SQL Editor → New Query** and execute the entire [`supabase_schema.sql`](./supabase_schema.sql) script. This creates:
   - `public.profiles` linked 1-to-1 with `auth.users(id)`
   - Strict Row Level Security (RLS) policies (`auth.uid() = id`)
   - Auto-create profile trigger (`on_auth_user_created`) and timestamp trigger (`on_profiles_updated`)
3. In **Authentication → URL Configuration**:
   - Add Redirect URL: `pk.edu.comsats.fa24bcs114.vaultid://auth-callback`
4. In **Authentication → Providers → Email**:
   - Ensure **Email** provider is enabled and **Confirm email** is enabled to test the full verification workflow.
5. Copy your **Project URL** and **Publishable / `anon` public key** from **Project Settings → API**.

---

## Running the App Securely

### Option A — `--dart-define` Flags (Recommended)
```bash
flutter pub get
flutter run \
  --dart-define=SUPABASE_URL=https://YOUR-PROJECT-REF.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_PUBLIC_SUPABASE_ANON_KEY
```

### Option B — `--dart-define-from-file` (Git-Ignored Local File)
1. Copy `supabase_config.example.json` to `supabase_config.json` (already listed in `.gitignore`).
2. Fill in your real `SUPABASE_URL` and public `SUPABASE_ANON_KEY`.
3. Run:
```bash
flutter run --dart-define-from-file=supabase_config.json
```

### Option C — In-App Runtime Connection Dialog
If launched without `--dart-define` values, tap the **Supabase Connection** (`dns`) icon on the Login or Register screen to enter your Project URL and public anon key locally (persisted only on-device via `SharedPreferences`).

---

## Security Notes
- **Never commit** `supabase_config.json`, `.env`, or any real API keys to Git.
- **Never use** a Supabase `service_role` secret key inside a mobile app — `SupabaseConfig` actively rejects keys containing `service_role`.
- Protected routes (`/home`, `/profile`) enforce strict authentication guards both at the `onGenerateRoute` level and inside screen state.

---

## Verification & Testing

```bash
flutter analyze
flutter test
```

---

## Screenshots Checklist (`Screenshots/`)

Capture live screenshots from a real device or Android emulator and save them inside `Screenshots/`:
- [ ] `01_registration_screen.png` — Registration form with Password Strength Meter
- [ ] `02_email_confirmation_screen.png` — Email Confirmation screen with countdown timer
- [ ] `03_login_screen.png` — Sign In screen with Remember Session toggle
- [ ] `04_home_screen.png` — Authenticated Home Dashboard with email & User ID
- [ ] `05_supabase_auth_table.png` — Supabase Dashboard Authentication Users table


## Application Output Screenshots

<p align="center">
  <img src="Screenshots/01_onboarding_welcome.png" width="240" alt="VaultID 114 Onboarding Welcome" />
  &nbsp;
  <img src="Screenshots/02_registration_screen.png" width="240" alt="VaultID 114 Registration & Strength Meter" />
  &nbsp;
  <img src="Screenshots/03_email_confirmation_screen.png" width="240" alt="VaultID 114 Email Confirmation" />
</p>
<p align="center">
  <img src="Screenshots/04_login_screen.png" width="240" alt="VaultID 114 Login Screen" />
  &nbsp;
  <img src="Screenshots/05_home_dashboard_screen.png" width="240" alt="VaultID 114 Authenticated Home Dashboard" />
  &nbsp;
  <img src="Screenshots/06_profile_security_screen.png" width="240" alt="VaultID 114 Profile & Security" />
</p>
