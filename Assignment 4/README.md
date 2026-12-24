# VeritasReg 114 — Offline-First University Registrar & Student Management System

**Course:** Mobile Application Development — Assignment 4  
**Student Name:** Harry  
**Registration Number:** `FA24-BCS-114`  
**Package Name:** `veritas_reg_114`  
**Framework:** Flutter 3.24.3 / Dart 3.5.3

---

## Overview

**VeritasReg 114** is an enterprise-grade, **offline-first** university registrar and student management Flutter application. All student records are persisted immediately in an on-device **SQLite** database (`sqflite` + `sqflite_common_ffi`) so registrars can enroll, search, filter, update, and archive students at native speed even with zero internet connectivity. Whenever connectivity is available or restored, a resilient **background synchronization engine** automatically reconciles local pending changes and soft-delete tombstones with a **Supabase PostgreSQL** cloud database.

---

## Visual Identity

Designed around an institutional academic administration aesthetic:
- **Primary:** Deep Forest Green (`#143D2B`)
- **Secondary:** Rich Emerald (`#1E6F4E`)
- **Canvas:** Warm Ivory (`#F7F4EC`)
- **Cards:** Pure White (`#FFFFFF`) with Warm Parchment borders (`#E4DEC9`)
- **Accent:** Burnished Gold (`#B8924A`)
- **Sync Status Semantic Badges:**
  - **Synced:** Emerald (`#1B7A4E`)
  - **Pending:** Amber-Gold (`#C4841D`)
  - **Syncing:** Teal-Sage (`#2A7B76`)
  - **Failed:** Crimson (`#B9382C`)
- **Typography:** `Manrope` via `google_fonts` with tabular figures (`FontFeature.tabularFigures`) for Roll Numbers, KPIs, and audit timestamps.
- **Custom Graphics:** Custom-painted heraldic `AcademicCrest` (`CustomPainter`) on Splash & Onboarding, plus a custom-painted horizontal `SemesterDistributionChart` (`CustomPainter`) on the Dashboard.
- **Adaptive Shell:** `NavigationRail` on wide/tablet displays (`>= 840px`) and refined Forest-Ivory `NavigationBar` on mobile viewports.

---

## All 10 Implemented Screens

1. **SplashScreen** — Animated `AcademicCrest` seal, SQLite bootstrap, and interrupted-sync crash recovery check.
2. **OnboardingScreen** — 3-step registrar walkthrough (Offline-First SQLite, Automatic Cloud Sync, Complete Student Lifecycle), persisted via `SharedPreferences` and replayable from Settings.
3. **MainDashboardScreen** — Live SQLite KPI cards (Total Students, Active Students, Recently Added 7d, Total Departments, Synced, Pending, Failed), custom `CustomPainter` Semester Distribution bar chart, Quick Actions (Add Student, Manual Sync, Search Registry), Quick Search bar, and Recent Student Records.
4. **StudentManagementScreen** — Student directory cards with deterministic initials avatar, Roll No, Reg No, Department, Semester, Contact info, Sync Status badge; live search, Department filter chips, Semester filter dropdown, Sort options (Name A–Z, Recently Updated, Roll No, Semester), pull-to-refresh sync, and Add Student FAB.
5. **AddStudentScreen** — Full validated enrollment form (Full Name, Roll Number, Registration Number, Email, Phone, Department, Semester 1–8, optional Gender, Address, Notes) with case-insensitive duplicate Roll & Registration Number prevention and inline errors.
6. **StudentDetailsScreen** — Full student dossier, Sync Status & Version/Audit metadata card (UUID, version, timestamps, last error with direct retry), Edit button, and Soft-Delete confirmation dialog.
7. **EditStudentScreen** — Pre-populated validated form; duplicate validation excludes current record; increments `version`, marks `pending`, and triggers background sync.
8. **SearchFilterScreen** — Dedicated multi-facet search by Name, Roll Number, or Registration Number with multi-select Department chips, multi-select Semester chips, Sync Status filter, Sort selector, live match counter, and Clear All Filters.
9. **SyncDashboardScreen** — Live Pending/Syncing/Synced/Failed counters, Cloud/Network status banner, Last Sync timestamp, **Manual Sync Now**, **Retry Failed Sync**, and filterable chronological **Synchronization Logs** feed.
10. **SettingsScreen** — Local SQLite telemetry (Active records, Tombstones, Sync logs), Cloud Supabase Connection Status & **Configure Supabase Connection** dialog (with Test & Reset), Auto-Sync toggle & Background Retry interval picker, Replay Onboarding, and Application Info.

---

## Feature-Based Project Structure

```text
lib/
├── core/
│   ├── constants/academic_constants.dart
│   ├── theme/veritas_theme.dart
│   └── widgets/
│       ├── academic_crest.dart
│       ├── sync_status_badge.dart
│       └── veritas_card.dart
├── data/
│   ├── local/local_database.dart
│   ├── models/
│   │   ├── registrar_models.dart
│   │   ├── student_record.dart
│   │   └── sync_log_entry.dart
│   ├── remote/student_cloud_data_source.dart
│   ├── repositories/student_repository.dart
│   └── services/
│       ├── connectivity_service.dart
│       ├── preferences_service.dart
│       └── sync_engine.dart
├── features/
│   ├── dashboard/
│   │   ├── main_dashboard_screen.dart
│   │   └── widgets/semester_distribution_chart.dart
│   ├── onboarding/onboarding_screen.dart
│   ├── search/search_filter_screen.dart
│   ├── settings/settings_screen.dart
│   ├── shell/app_shell_screen.dart
│   ├── splash/splash_screen.dart
│   ├── students/
│   │   ├── add_student_screen.dart
│   │   ├── edit_student_screen.dart
│   │   ├── student_details_screen.dart
│   │   ├── student_management_screen.dart
│   │   └── widgets/
│   │       ├── student_form_view.dart
│   │       └── student_record_card.dart
│   └── sync/sync_dashboard_screen.dart
├── providers/registrar_providers.dart
└── main.dart
```

---

## Offline-First Architecture & Synchronization Guarantees

### Local SQLite Schema (`students` & `sync_logs`)
- **Primary Keys:** Client-generated UUID v4 (`id TEXT PRIMARY KEY`) guarantees idempotent upserts across retries and offline creation.
- **Duplicate Prevention:** Case-insensitive repository checks backed by SQLite partial unique indexes on active (`deleted_at IS NULL`) `LOWER(roll_number)` and `LOWER(registration_number)`.
- **Soft-Delete Tombstones:** Deleting a student sets `deleted_at` (UTC ISO-8601), increments `version`, and marks `sync_status = 'pending'`. The tombstone syncs cleanly to Supabase so other devices also observe the deletion, while freeing the Roll/Reg number for active re-enrollment.
- **Crash / Restart Recovery:** On every app launch, `LocalDatabase.recoverInterruptedSyncs()` resets any row stuck in `syncing` back to `pending` and records an audit entry.

### Real Cloud Synchronization & Resilience
- **Connectivity Trigger + Real HTTP Error Handling:** `connectivity_plus` triggers automatic sync when connectivity returns, complemented by a configurable periodic retry timer. Network reachability is never blindly assumed: every Supabase request runs with explicit timeouts and `try/catch` error translation (`PostgrestException`, `SocketException`, `TimeoutException`, `ClientException`).
- **Partial Failure Isolation:** Records in a sync batch are uploaded independently; if 1 of 5 fails, the healthy 4 transition to `synced` while the failing record transitions to `failed` with its exact error saved in `last_error` and `sync_logs`—ready for **Retry Failed Sync**.

### Conflict Resolution Strategy (Version + UTC Timestamp Last-Write-Wins Without Silent Overwrite)
Before overwriting an existing cloud record during push:
1. `SyncEngine` fetches the remote record by UUID `id`.
2. If the remote record exists and has differing content:
   - **Remote Strictly Newer** (`remote.updated_at > local.updated_at`, or equal timestamps with `remote.version > local.version`): the newer remote record is **preserved locally** rather than silently overwritten, and a `conflict` audit entry is written to `sync_logs`.
   - **Local Newer**: the engine guarantees monotonic versioning (`max(local.version, remote.version + 1)`), performs an idempotent `upsert` (`onConflict: 'id'`), and records a `conflict` resolution log entry.

---

## Supabase PostgreSQL Setup

1. Create a free Supabase project at [supabase.com](https://supabase.com).
2. Open the **SQL Editor** in your Supabase dashboard and execute [`supabase_students_schema.sql`](supabase_students_schema.sql). This creates:
   - `public.students` with all required columns and semester/version check constraints
   - Case-insensitive partial unique indexes on active `roll_number` and `registration_number`
   - `updated_at` trigger (`trg_students_updated_at`)
   - Row Level Security (RLS) policies
3. Copy your **Project URL** and **Public Anon Key** (never commit or use the private `service_role` key in the Flutter client). Reference format is shown in [`supabase_config.example.json`](supabase_config.example.json).

---

## Running the Application

### Option A: Pass Supabase credentials via `--dart-define`
```bash
flutter pub get
flutter run \
  --dart-define=SUPABASE_URL=https://your-project-ref.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-public-anon-key
```

### Option B: Configure at Runtime in Settings
Run the app directly without flags:
```bash
flutter run
```
Then open **Settings → Configure Supabase Connection**, enter your Supabase URL and public anon key, tap **Test**, and tap **Save** (persisted securely on-device via `SharedPreferences`).

---

## Verification & Automated Tests

Run static analysis and the complete automated test suite (real SQLite via `sqflite_common_ffi`, offline/reconnect/conflict/restart/tombstone integration tests, and Flutter widget tests):

```bash
flutter analyze
flutter test
```

---

## Live Screenshot Capture Checklist (`Screenshots/`)

After running the app on an Android device/emulator, capture live screenshots into `Screenshots/`:
1. `01_splash_screen.png` — Animated VeritasReg 114 crest splash
2. `02_onboarding.png` — 3-step registrar walkthrough
3. `03_dashboard_kpis.png` — Dashboard KPIs, Semester Distribution chart, and Recent Records
4. `04_student_management.png` — Student Registry with Sync badges, filters, and search
5. `05_add_student_form.png` — Enrollment form with validation / duplicate protection
6. `06_student_details.png` — Student Dossier & Sync/Version Audit card
7. `07_edit_student.png` — Edit Student Dossier screen
8. `08_advanced_search.png` — Multi-facet Search & Filter screen
9. `09_sync_center.png` — Sync Center counters, Manual Sync / Retry Failed, and Audit Logs
10. `10_settings_cloud_config.png` — Settings screen & Supabase Connection dialog


## Application Output Screenshots

<p align="center">
  <img src="Screenshots/01_main_dashboard.png" width="230" alt="VeritasReg 114 Main Dashboard" />
  &nbsp;
  <img src="Screenshots/02_student_management.png" width="230" alt="VeritasReg 114 Student Management" />
  &nbsp;
  <img src="Screenshots/03_add_student_form.png" width="230" alt="VeritasReg 114 Add Student Form" />
  &nbsp;
  <img src="Screenshots/04_student_details.png" width="230" alt="VeritasReg 114 Student Details" />
</p>
<p align="center">
  <img src="Screenshots/05_edit_student_form.png" width="230" alt="VeritasReg 114 Edit Student" />
  &nbsp;
  <img src="Screenshots/06_search_and_filter.png" width="230" alt="VeritasReg 114 Search & Filter" />
  &nbsp;
  <img src="Screenshots/07_sync_dashboard.png" width="230" alt="VeritasReg 114 Sync Dashboard" />
  &nbsp;
  <img src="Screenshots/08_offline_functionality.png" width="230" alt="VeritasReg 114 Offline Queue Mode" />
</p>
