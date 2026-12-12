# Darna – Household Management for Algerian Families

**Darna** ("our home") is a Flutter app that helps an Algerian household keep track of its **bills**, **payments**, **tasks** and **who is responsible for what**, in **English, French and Arabic**.

- **Main target:** Android.
- **Also runs on:** Windows and the web.
- **Accounts and the shared household:** Supabase.
- **Bills, payments, tasks and settings:** a local SQLite database on each device.

> **Status – 11 December 2026** (branch `manel`)
> - All course requirements are implemented: Cubit, local database, localization, backend, external service, Firebase Cloud Messaging.
> - **344 automated tests pass.** `flutter analyze` reports no errors or warnings, only info notices that `material.dart` is deprecated (they come from `google_fonts` 9).
> - A release APK builds and has been tested on real Android phones.

---

## Contents

1. [Features](#1-features)
2. [Course requirements and where they are](#2-course-requirements-and-where-they-are)
3. [Try it](#3-try-it)
4. [Architecture](#4-architecture)
5. [Technology](#5-technology)
6. [Backend (Supabase)](#6-backend-supabase)
7. [Tests](#7-tests)
8. [Known limitations](#8-known-limitations)
9. [Documentation](#9-documentation)
10. [History](#10-history)

---

## 1. Features

| Area | What you can do |
|---|---|
| **Accounts** | Register, sign in, sign out, ask for a password-reset email (real Supabase accounts). An offline **demo mode** works without any account. |
| **Household** | Your household is created at your first sign-in. Invite people with a single-use code (`DARNA-XXXXXX`, valid 7 days), sent with **Share code** (WhatsApp, SMS, email…) or **Copy code**; they join from their own account. Roles: owner, admin, member. Several accounts on one phone each keep their own household. |
| **Bills** | Add bills for electricity, water, gas, rent and housing installments (AADL): amount, due date, provider, reference, who is responsible. Edit, reassign or **delete** a bill. Search and filter (upcoming, paid, overdue). |
| **Payments** | Record a payment (amount, date, who paid, note). The bill turns **Paid**. Payment history, 3-month average, and a "Worth a look" alert when a bill is much higher than usual. Installment plans count the paid installments. |
| **Planner** | Tasks, events and purchases with a date and an assignee. Tick to complete, **delete** with the bin. Month calendar on the Planner tab and a Planner calendar with an agenda. |
| **Public holidays** | Algerian public holidays on both calendars (red dot and name), from the Nager.Date web service. Saved for offline use. |
| **Family Space** | Members and pending invites, who handles which bill, shared view of tasks, member details, assign a responsibility. |
| **Dashboard** | This month's total, the share paid, payments per month, housing-installment progress, next due dates, financial details. |
| **Notifications** | On Android: permission, device token (shown in Settings), notifications when the app is open, in the background or closed. **The server notifies the household when someone joins** ("New member in …", in each phone's language); tapping it opens the Family tab. Tapping a notification with a `bill_id` opens that bill. |
| **Languages** | English, French and Arabic, with a full right-to-left layout in Arabic. Chosen in Settings and kept after restarting. Dinar amounts and dates follow the language. |

Screens that belong to later versions open safely and say "coming after the MVP": salary distribution, bill anomaly investigation, help, privacy, security, terms, reminder time.

---

## 2. Course requirements and where they are

| Requirement | How Darna meets it | Main code |
|---|---|---|
| **Cubit state management** | 7 Cubits (`AuthCubit`, `BillsCubit`, `TasksCubit`, `FamilyCubit`, `SettingsCubit`, `HolidaysCubit`, `NotificationsCubit`) with `Equatable` states. Screens read with `context.watch` and change data only through Cubit methods. | `lib/features/*/logic/`, `lib/app.dart` |
| **Local database** | SQLite (`sqflite`) with 7 tables, foreign keys and transactions. Data survives closing the app. Also on Windows (`sqflite_common_ffi`) and the web (`sqflite_common_ffi_web`). | `lib/core/database/`, `lib/features/*/data/sqflite_*` |
| **Localization** | Official `flutter_localizations` + `intl` + ARB files for EN / FR / AR, a language picker, and an RTL layout. | `lib/l10n/`, `lib/core/utils/l10n.dart` |
| **Partial backend** | Supabase Auth, the household, members, invite/join (SQL function `join_household_by_code`), profiles and device tokens. All tables are protected by Row Level Security. | `lib/features/auth/data/`, `lib/features/family/data/`, `supabase/` |
| **External service** | The Nager.Date public-holidays API for Algeria (`DZ`), with an offline cache. | `lib/features/planner/data/nager_holidays_repository.dart` |
| **Firebase Cloud Messaging** | `firebase_messaging` + `flutter_local_notifications`, tokens saved in Supabase, tap opens the bill. A Supabase Edge Function sends "someone joined" through the FCM HTTP v1 API. | `lib/core/services/`, `lib/features/profile/logic/notifications_cubit.dart`, `supabase/functions/send-push/` |

---

## 3. Try it

### On an Android phone

Install the release APK (shared separately, not stored in Git). It connects to the project's Supabase backend, so you can create a real account. If Android warns about an unknown app, choose **More details → Install anyway**.

### From the source

Requirements: Flutter 3.50 (stable), Dart SDK `^3.13.7`.

```bash
flutter pub get
flutter run                      # offline demo mode, no account needed
flutter test                     # 344 tests
flutter analyze
```

**With real accounts** (Supabase). Put the project URL and publishable key in a file `supabase_env.json`; it is in `.gitignore` and must never be committed:

```json
{ "SUPABASE_URL": "https://<project>.supabase.co", "SUPABASE_ANON_KEY": "<publishable key>" }
```

Then:

```bash
flutter run --dart-define-from-file=supabase_env.json
flutter build apk --release --dart-define-from-file=supabase_env.json
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`. If the build crashes with "Gradle build daemon disappeared", the PC is short of memory: run `android\gradlew --stop` and close other heavy programs.

### Demo mode

Without Supabase keys, the app opens with the demo household **"Larbi household"**. The bill and task dates are placed around the day the app was first started. The demo sign-in accepts **any password**:

| Sign in with | You are |
|---|---|
| `maya.larbi@example.com` | Maya Larbi, owner |
| `omar.larbi@example.com` | Omar Larbi, admin |
| `lina.larbi@example.com` | Lina Larbi, member |
| any other email | the owner, named from the email |

Joining a household with a code needs a real account.

---

## 4. Architecture

```mermaid
flowchart LR
    UI["Screens<br/>presentation"] -- "methods" --> C["Cubits + rules<br/>logic"]
    C -- "new state" --> UI
    C --> R["Repositories<br/>data"]
    R --> DB[("SQLite<br/>bills, payments, tasks,<br/>settings, household copy")]
    R --> SB["Supabase<br/>Auth + Postgres (RLS)"]
    R --> ND["Nager.Date API"]
    FCM["Firebase Cloud Messaging"] --> C
```

- **Feature-first folders:** `lib/features/<feature>/{data, logic, presentation}` for `auth`, `bills`, `dashboard`, `family`, `home`, `planner`, `profile`, `salary`. Shared code is in `lib/core/` (config, constants, database, router, services, theme, utils, widgets).
- **Repositories behind interfaces:** each feature has an interface with an in-memory version (tests) and a SQLite version (the app). The family feature adds a version that syncs with Supabase. The Cubits only know the interface.
- **One place builds everything:** `AppDependencies` (`lib/core/config/`) creates the repositories; `DarnaApp` creates the Cubits with a `MultiBlocProvider`.
- **Navigation:** no router package. `AppShell` (`lib/core/router/app_shell.dart`) holds the 5 tabs and opens every other screen through callbacks.
- **Start-up order** (`lib/main.dart`): Firebase (Android) → date formats → Supabase (if keys are given) → database → app.
- **Pure rules:** bill status, month summary, averages and task rules are plain functions in `bill_rules.dart` and `task_rules.dart`, tested without any database or screen.

The full explanation, with diagrams and code walk-throughs, is in [docs/DARNA_TECHNICAL_DOCUMENTATION.md](docs/DARNA_TECHNICAL_DOCUMENTATION.md).

---

## 5. Technology

| Package | Used for |
|---|---|
| Flutter 3.50 / Dart 3.14 | the app |
| `flutter_bloc` + `equatable` | Cubits and states |
| `sqflite`, `sqflite_common_ffi`, `sqflite_common_ffi_web`, `path`, `path_provider` | local SQLite on Android/iOS, Windows and the web |
| `flutter_localizations` + `intl` | EN / FR / AR texts, dates and numbers |
| `supabase_flutter` | accounts, household, invitations, profiles, device tokens |
| `http` | Nager.Date public holidays |
| `firebase_core`, `firebase_messaging`, `flutter_local_notifications` (22.x) | push notifications on Android |
| `flutter_svg`, `google_fonts` | icons, the Manrope font (Tajawal bundled for Arabic) |
| `flutter_test`, `bloc_test`, `flutter_lints` | tests and lint rules |

---

## 6. Backend (Supabase)

Everything is in `supabase/`:

| File | Content |
|---|---|
| `migrations/20261126000001_initial_schema.sql` | tables: `profiles`, `households`, `household_members`, `household_invitations`, `bills`, `bill_payments`, `expenses`, `tasks` |
| `migrations/20261126000002_triggers_and_functions.sql` | new-user profile, creator becomes owner, RLS helper functions, `join_household_by_code` |
| `migrations/20261126000003_rls_policies.sql` | Row Level Security on every table |
| `migrations/20261126000004_membership_security_refinements.sql` | role rules, last-owner protection, `transfer_household_ownership` |
| `migrations/20261209000005_app_alignment.sql` | `profiles.phone`, `device_tokens` |
| `migrations/20261209000006_api_grants.sql` | table access for signed-in users |
| `migrations/20261212000007_member_joined_push.sql` | token language, `pg_net`, the trigger that sends "someone joined" |
| `functions/send-push/` | Edge Function that sends push notifications (FCM HTTP v1); setup in its `README.md` |
| `tests/rls_verification.sql` | 23 security checks, one PASS/FAIL line each; its test data is always undone |

**Set-up:** run the migrations in filename order in the Supabase SQL Editor, then `tests/rls_verification.sql` (all PASS). For server notifications, deploy `functions/send-push` and add its secrets as its `README.md` explains.

**Security model:**
- Roles: owner / admin / member.
- Only owners can create or promote owners. Admins can add admins and members.
- The last owner can't be removed or demoted.
- Invite codes are single-use and expire after 7 days.
- Every table is limited to the members of its household.

Note: a free Supabase project is paused after about a week without activity. Open the dashboard before a demo.

---

## 7. Tests

`flutter test` runs **344 tests** in about a minute, with no network and no real Supabase or Firebase.

| Folder | What it covers |
|---|---|
| `test/features/*/logic/` | Cubits and pure rules (bill status, averages, tasks, auth, family, settings, notifications) |
| `test/core/` | database tables and file reopening, SQLite repositories, formatting, error codes, clock |
| `test/features/family/`, `test/features/planner/` | the online household with a fake server, holidays and their cache |
| `test/flows/` | whole user flows on a phone-sized screen: add and pay a bill, delete, tasks, family, invite and join, dashboard, holidays, notifications, settings, and an end-to-end run |
| `test/l10n/` | French and Arabic texts, right-to-left layout |

The helpers in `test/helpers/` replace the outside services: `pumpWithStore` / `TestHousehold`, `openTestDatabase()`, `FakeServer`, `FakeNotificationService`, `StaticHolidaysRepository`.

---

## 8. Known limitations

These are known and planned. See [docs/REMAINING_WORK.md](docs/REMAINING_WORK.md) and [docs/COMPLETION_PLAN.md](docs/COMPLETION_PLAN.md).

- **Bills, payments and tasks stay on each device.** Members share the household and the member list, but not each other's bills and tasks yet.
- **Few automatic notifications yet:** the server sends "someone joined"; bill reminders and "bill added / paid" messages are planned (they need shared bills). Notifications are Android only.
- A paid monthly bill doesn't move to next month by itself; edit its due date.
- No screens yet to change roles, remove a member, leave a household, change the password or delete the account (the database already enforces the role rules).
- The "forgot password" email is sent, but setting the new password inside the app isn't finished.
- Salary distribution and anomaly investigation show example content.
- The APK is signed with the debug key, which is fine for testing but not for Google Play.

---

## 9. Documentation

| File | For |
|---|---|
| [docs/DARNA_TECHNICAL_DOCUMENTATION.md](docs/DARNA_TECHNICAL_DOCUMENTATION.md) | how everything works: architecture, database, backend, workflows, code explained line by line, Q&A |
| [docs/README.md](docs/README.md) | the submission plan, phase by phase, with the final test checklist (Appendix D) |
| [docs/REMAINING_WORK.md](docs/REMAINING_WORK.md) | everything not done yet |
| [docs/COMPLETION_PLAN.md](docs/COMPLETION_PLAN.md) | phases to finish the app after the submission |
| [docs/PHASE_REPORT_HOUSEHOLD_AND_PUSH.md](docs/PHASE_REPORT_HOUSEHOLD_AND_PUSH.md) | the last phase: one household per account, invite sharing, server push "someone joined" |
| [supabase/functions/send-push/README.md](supabase/functions/send-push/README.md) | how server push notifications work, their setup and troubleshooting |
| [AGENTS.md](AGENTS.md) | commands, code map and conventions for contributors |

**Main conventions:**
- Colours come from `DarnaColors`.
- Every text comes from `context.l10n`, in all three `.arb` files.
- Layouts must work right to left.
- Screens change data only through Cubits.
- Imports use `package:darna_app/...`.
- Run `flutter analyze` and `flutter test` before every commit.

---

## 10. History

| Commit | Step |
|---|---|
| `5c6b382`, `947cdea` | Supabase schema, RLS and membership security |
| `1a8feb1`, `7d50377` | UI prototype from Figma: about 40 screens and the UI kit |
| `ad0f61d` | working MVP on demo data |
| `c903fdb` | Darna app icon and name |
| `d092b49` | feature-first structure, pure rules, seed data and clock |
| `a8797ae` | Cubit state management with repositories |
| `f91ce56` | local SQLite database |
| `bb47aac` | English, French and Arabic, right to left, language picker |
| `5533da3` | Supabase accounts and household, invite and join |
| `8935a51`, `69f21a1` | Planner calendar, public holidays from Nager.Date |
| `60119c7` | push notifications (FCM), logo and icons, release APK preparation |
| `1ee47aa` | data saved on Windows and the web |
| `98edfdc` | each account has its own household on the device; delete bills and tasks; Settings rows |
| (next commit) | share invite codes; server push when someone joins the household |
