# Darna – Smart Household Management App

Darna is a Flutter mobile app that helps Algerian households organize recurring bills, payments, shared tasks and family responsibilities in one place.

This README is the **project handover**: where the code stands today, what has been built and how, which tools and patterns are used, and what remains to finish the project.

> **Snapshot – 8 December 2026**
> - Branch **`manel`**, last commit `ad0f61d` "feat: working MVP on demo data".
> - **MVP complete on dummy data:** every primary use case works end to end.
> - **142 automated tests pass**; `flutter analyze` reports 0 problems (54 info notices, all the same `material.dart` deprecation).
> - **Not committed yet:** the new app icon and app name ("Darna" instead of "darna_app") across Android, iOS, web, Windows, macOS and Linux. See [§10](#10-housekeeping-before-the-next-commit).

---

## Contents
1. [Project goal and scope](#1-project-goal-and-scope)
2. [Running the app](#2-running-the-app)
3. [What works today](#3-what-works-today)
4. [Technology used](#4-technology-used)
5. [Architecture](#5-architecture)
6. [Data model and business rules](#6-data-model-and-business-rules)
7. [Code map](#7-code-map)
8. [Tests](#8-tests)
9. [Current state, screen by screen](#9-current-state-screen-by-screen)
10. [Housekeeping before the next commit](#10-housekeeping-before-the-next-commit)
11. [Roadmap to finish the project](#11-roadmap-to-finish-the-project)
12. [Conventions for contributors](#12-conventions-for-contributors)
13. [History of the work](#13-history-of-the-work)

---

## 1. Project goal and scope

**Product MVP scope** (from the project progress report):
- registration and login
- households and member management
- bills and recurring obligations (electricity, water, gas, internet, rent, installments)
- payment history
- household expenses
- Family Space for assigning and tracking tasks
- to-do list
- dashboard
- profile and settings

**Out of scope for the MVP:**
- direct payments (ECCP/Flexy)
- OCR
- push notifications
- salary distribution
- advanced analytics

**Course brief for the MVP submission:**
- screenshots of the screens created in Dart, plus the Dart files;
- a minimal functional mobile app demonstrating the primary use cases;
- **dummy data is enough**: no backend, relational database or external services required.

So the app currently runs entirely on **in-memory demo data**. The Supabase schema in `supabase/` is ready for the next phase but **not connected**.

---

## 2. Running the app

```bash
flutter pub get
flutter run            # Android emulator / phone, Chrome, or Windows
flutter test           # 142 tests, ~1 minute
flutter analyze        # expect only "info" notices about material.dart
flutter build web      # verified to build
```

**Toolchain:**
- Flutter 3.50.1 (stable) and Dart SDK `^3.13.7`
- the lockfile requires Flutter ≥ 3.47

### Demo accounts
There's no password check; any password works.

| Log in with | You are |
|---|---|
| `maya.larbi@example.com` or `+213 555 0148` | Maya Larbi – Household owner |
| `omar.larbi@example.com` | Omar Larbi – Admin |
| `lina.larbi@example.com` | Lina Larbi – Member |
| any other email, e.g. `sara.k@x.dz` | the household owner, named from the email ("Sara K") |
| **Register** with a full name | the household owner, with that name |

### Demo data
**"Today" is fixed at 16 June 2026**, so the data always looks the same.

| Bill | Amount | Due | Responsible | Status |
|---|---|---|---|---|
| Electricity (Sonelgaz) | 4,800 DZD | Jun 18 | Omar | Upcoming |
| Water (SEAAL) | 1,600 DZD | Jun 20 | Maya | Upcoming |
| Gas (Sonelgaz) | 2,100 DZD | Jun 12 | Omar | **Overdue** |
| Rent | 35,000 DZD | Jun 1 | Maya | Paid |
| Housing installments (AADL) | 12,500 DZD | Jun 28 | Maya | Upcoming · 36 of 120 paid |

The seed data also includes:
- payments for March to May, so screens can show history and averages;
- 5 tasks (3 open, 2 done);
- 3 members.

**Nothing is saved:** all data resets when the app restarts.

---

## 3. What works today

| Area | Features |
|---|---|
| **Auth** | Welcome → Register (validated: name, email, password ≥ 8 characters, confirmation) or Log in (validated) → Home. Logging in decides who "you" are. Forgot password shows the "check your inbox" state (no email is sent). Log Out (Settings) asks for confirmation. |
| **Home** | Greeting with your name. "Next up" card for the next unpaid bill. Each service card opens that service: its bill, a filtered list, or Add Bill. Bell with reminders (overdue bills, bills due within 7 days, today's tasks). Household chip opens Family Space. Quick access buttons. "Don't forget" task card. "Planner →" opens the calendar. |
| **Bills** | All Bills with status filters (All, Upcoming, Paid, Overdue), search and monthly summary. **Add bill** (choose service → validated form → confirmation). **Bill details**: payment history, 3-month average, "Worth a look" alert when a bill is ≥ 15% above its average, installment progress. **Record a payment** (amount, date, who paid, note). **Edit bill**. |
| **Planner** | To-do list (Today/Overdue, Upcoming, Completed; Everyone or Mine). Tick to complete, untick to reopen. **Create task** (title, type, date, assignee, notes). **Calendar**: month navigation, activity dots, list for the selected day, "Coming up". |
| **Family Space** | Members with roles; pending invites show their code. Weekly overview. Who handles which bill. Shared tasks. **Invite** (validated; creates a single-use `DARNA-XXXX` code). **Member details** (bills, tasks, totals). **Assign responsibility**: hand an unpaid bill to someone, or create a purchase or task for them. |
| **Dashboard** | Remaining to record, paid and unpaid totals, % recorded as paid, payment bars for the last 3 months, housing installment progress, next due dates. **Financial details**: bills grouped by type with totals, plus this month's payments. |
| **Profile** | Real name, role, email and phone. **Edit Profile** form (validated, including a duplicate-email check). Household card. Settings. Help & support. |
| **Out of scope (safe)** | Salary distribution, Bill anomaly and Investigate electricity open without errors. Their edit actions say "coming after the MVP". |
| **Branding** | App icon (gold house on Darna green) and the name "Darna" on every platform. See [§10](#10-housekeeping-before-the-next-commit). |

Every action updates the whole app immediately. For example, recording a payment updates Bill details, All Bills, Home, the Dashboard, the Calendar and Family Space.

---

## 4. Technology used

| What | Used for | Version |
|---|---|---|
| **Flutter / Dart** | the whole app | Flutter 3.50.1, Dart ^3.13.7 |
| **Material 3** (`useMaterial3: true`) | base widgets, date picker, dropdowns, bottom sheets, snackbars, dialogs | SDK |
| `flutter_svg` | icons in `assets/icons/*.svg` | 2.5.1 |
| `google_fonts` | Manrope font (`DarnaTheme`) | 9.0.0 |
| `cupertino_icons` | Flutter template default | 1.0.9 |
| `flutter_test` + `flutter_lints` | widget/unit tests, lint rules | SDK / 6.0.0 |
| **State management** | `ChangeNotifier` + `InheritedNotifier`, from the Flutter SDK; **no third-party state package** | SDK |
| **Navigation** | `Navigator` with `MaterialPageRoute` (named route settings for multi-step flows); **no router package** | SDK |
| **Supabase / PostgreSQL** | schema, RLS and SQL functions in `supabase/`, **not yet used by the app** | – |
| Python + Pillow | one-off generation of the app icon sizes; not part of the app | – |

**Design source:** Figma (style "Calm Premium Fintech"). Colours are in `lib/core/theme/darna_colors.dart`. The main green is `#0F4D46`, the gold is `#D4AF37`, and the ivory background is `#F7F3E8`.

---

## 5. Architecture

```
            ┌───────────────────────────── DarnaApp (main.dart) ─────────────────────────────┐
            │  DarnaScope(store: DemoStore)   ← one store for the whole app                   │
            │     └─ MaterialApp                                                              │
            │          ├─ auth routes: Welcome · Login · Register · Forgot  (simple switch)   │
            │          └─ AppShell (5 tabs: Home · Dashboard · Family · Planner · Profile)    │
            │               └─ pushes every other screen and wires all callbacks              │
            └─────────────────────────────────────────────────────────────────────────────────┘
```

Every screen follows the same rules:
1. **Reading data:** `final store = DarnaScope.of(context);`. Screens no longer hard-code data.
2. **Changing data:** call a store method (see [§6](#6-data-model-and-business-rules)). The store calls `notifyListeners()` after every change, so every screen that depends on it rebuilds by itself.
3. **Navigation:** screens never navigate directly. They expose callbacks (`onBillTap(String id)`, `onSaveBill(String id)`, `onBack`, …), and **`lib/screens/app_shell.dart`** decides where each one goes.
4. **Multi-step flows** use named routes, so finished steps are removed:
   - Choose service → Add bill → Bill created: Back from Bill created skips the filled-in form.
   - Create task → Task created: works the same way.
5. **Formatting and validation** live in `lib/core/format.dart`: `formatDzd`, `formatShortDate`, `formatLongDate`, `formatMonthYear` and `parseAmount`. `parseAmount` rejects `""`, `abc`, `0` and `-5`, and accepts `1,600` or `110.00`.

> **Why this shape matters for the next phase:** `DemoStore` is the **only** place that holds data. Connecting Supabase means swapping its insides for repositories that call the backend. The screens and `app_shell.dart` can stay as they are (see [§11](#11-roadmap-to-finish-the-project)).

---

## 6. Data model and business rules

### Models (`lib/data/models.dart`)

| Model | Fields |
|---|---|
| `Member` | `id, name, email, phone, role (owner/admin/member), avatarAsset, isPending, inviteCode` |
| `Bill` | `id, service (electricity/water/gas/rent/housingInstallments), title, provider, reference, notes, recurrence, amount (int DZD), dueDate, responsibleId, totalInstallments?, paidInstallments` |
| `Payment` | `id, billId, amount, paidOn, forDueDate, paidById, note` |
| `HouseholdTask` | `id, title, dueDate, assigneeId, category (Task/Event/Purchase/Bill), notes, isDone, completedOn` |
| `MonthSummary` | `totalDue, totalPaid, paidCount, billCount, overdueCount` (+ `remaining`, `unpaidCount`) |

### Store API (`lib/data/demo_store.dart`)

| Group | Methods |
|---|---|
| Session | `signIn(email)`, `register(name, email)`, `signOut()`, `currentUser`, `me`, `updateProfile(name, email, phone)` |
| Members | `members`, `activeMembers`, `memberById`, `inviteMember(name, email, role)`, `hasMemberWithEmail`, `pendingInviteCount`, `billsFor(memberId)`, `tasksFor(memberId)` |
| Bills | `bills`, `billById`, `addBill(...)`, `updateBill(bill)`, `statusOf(bill)`, `nextUpcomingBill`, `installmentBill`, `monthSummary` |
| Payments | `recordPayment(...)`, `paymentsFor(billId)`, `paymentsIn(year, month)`, `recentAverage(billId)` |
| Tasks | `tasks`, `taskById`, `addTask(...)`, `toggleTask(id)`, `nextOpenTask`, `openTaskCount`, `completedThisMonth` |

### Business rules implemented
- **Bill status:**
  - **paid** if a payment exists for its current due date (`Payment.forDueDate == Bill.dueDate`);
  - otherwise **overdue** if the due date is before today;
  - otherwise **upcoming**.
- **Month summary:** totals and counts come from bill statuses. Recording a payment moves the bill's amount from "remaining" to "paid".
- **Installments:** recording a payment on a bill with a plan increases `paidInstallments`.
- **Recent average:** the mean of up to 3 earlier payments, excluding the current cycle. The "Worth a look" alert shows when the amount is ≥ 115% of that average and the bill is unpaid.
- **Next upcoming bill:** the earliest bill that isn't paid and isn't overdue. **Next open task:** the earliest open task.
- **Reminders (Home bell):**
  - overdue unpaid bills;
  - unpaid bills due within 7 days;
  - open tasks due today or earlier.
- **Invites:**
  - code format `DARNA-` plus 4 characters, with confusing ones (0/O/1/I) left out;
  - each code is unique;
  - the invitee appears as *pending*;
  - an email that already belongs to a member is rejected.
- **Login (demo):**
  - a member's email or phone signs in as that member;
  - any other email takes the owner's place and is named from the email;
  - registering takes the owner's place with the typed name.
- **Input validation:**
  - amounts must be > 0;
  - names and titles can't be empty;
  - emails must match `x@y.z`;
  - an email belonging to another member is rejected;
  - registration passwords must be ≥ 8 characters and match their confirmation.

---

## 7. Code map

About 19,200 lines of Dart in `lib/` and 2,300 in `test/`.

```
lib/
├─ main.dart                     DarnaApp, auth route switch, UI-kit showcase (dev only)
├─ core/
│  ├─ format.dart                formatting + parseAmount + service labels/artwork/icons
│  ├─ theme/darna_colors.dart    colour tokens          theme/darna_theme.dart  Manrope theme
│  └─ user/darna_user.dart       signed-in user value (name, email, phone)
├─ data/
│  ├─ models.dart                data classes (§6)
│  ├─ demo_store.dart            DemoStore: seed data, rules and actions (§6)
│  └─ darna_scope.dart           DarnaScope.of(context)
├─ screens/
│  ├─ app_shell.dart             5-tab shell + ALL navigation and callbacks
│  ├─ auth/        welcome, login, registration, forgot_password
│  ├─ home/        home_screen (hero, reminders sheet, services, quick access)
│  ├─ bills/       all_bills, choose_service, add_bill, bill_created, bill_details,
│  │               manual_record_payment, edit_bill, bill_details_payment (unused variant)
│  ├─ planner/     todo_list, create_task, task_created, planner_calendar
│  ├─ family/      family_space, invite_member, family_member_details, assign_responsibility
│  ├─ dashboard/   dashboard, financial_details
│  ├─ profile/     profile (with Edit Profile sheet), settings
│  └─ salary/      salary_distribution, bill_anomaly_alert, investigate_electricity (out of scope)
└─ widgets/      reusable UI kit — import via widgets.dart:
                 buttons, inputs, card, status badge, service tile, list rows (bill/task/member/
                 reminder), financial summary, alerts + confirmation dialog, bottom nav bar
assets/icons/    ~95 SVG icons          assets/images/  3D service art, avatars, illustrations
docs/branding/   darna_app_icon.png (1024 px master icon)
docs/plans/darna-mvp-demo.md   the MVP implementation plan that was followed
docs/README.md                 the submission implementation plan (Cubit, database, l10n, backend, FCM)
supabase/        migrations 0001–0004 (schema, triggers, RLS, membership security) + RLS test
test/            unit + widget + end-to-end tests (§8)
```

---

## 8. Tests

Run `flutter test`. **All 142 pass.**

| File | Covers |
|---|---|
| `test/data/demo_store_test.dart` | every store rule: statuses, totals, payments, averages, tasks, invites, login, profile |
| `test/core/format_test.dart` | money and date formatting, `parseAmount` |
| `test/flows/auth_flow_test.dart` | log in as different users, register, logout → login, Edit Profile |
| `test/flows/bills_list_test.dart` · `add_bill_test.dart` · `bill_details_test.dart` | bill list, filters, search, add, pay, edit, invalid input |
| `test/flows/tasks_test.dart` · `planner_calendar_test.dart` | to-do, create task, calendar |
| `test/flows/family_test.dart` | members, invite, member details, assign |
| `test/flows/dashboard_test.dart` | dashboard and financial details numbers |
| `test/flows/home_services_test.dart` · `home_header_test.dart` | Home service cards, bell, chip, links |
| `test/flows/smoke_test.dart` | **the whole app end to end** on a phone-sized screen, out-of-scope screens, logout |
| `test/widget_test.dart` | original auth navigation and UI-kit showcase |
| `test/helpers/pump_app.dart` | `pumpWithStore(tester, widget, {store})`: pumps a screen inside `DarnaScope` at phone size (430×932) |

**Tips for writing tests:**
- Use `DemoStore.seeded()`, or build a small `DemoStore(...)` for edge cases.
- Find fields by key, e.g. `ValueKey('add-bill-amount')`.
- Layout overflows fail a test automatically. That's how many layout bugs were caught.

---

## 9. Current state, screen by screen

| Screen | State |
|---|---|
| Welcome, Login, Register, Forgot password | ✅ Work. Login and register go through the store. Forgot password only shows the "sent" state. |
| Home | ✅ Fully driven by the store |
| All Bills, Choose service, Add bill, Bill created, Bill details, Record payment, Edit bill | ✅ Fully driven by the store |
| `BillDetailsPaymentScreen` | ⚠️ **Unused design variant.** Nothing opens it. Delete it or merge it into Bill details. |
| To-do, Create task, Task created, Planner calendar | ✅ Fully driven by the store |
| Family Space, Invite, Member details, Assign responsibility | ✅ Fully driven by the store |
| Dashboard, Financial details | ✅ Driven by the store; the salary "monthly plan" block is labelled *Preview · after MVP* |
| Profile (+ Edit Profile) | ✅ Driven by the store |
| Settings | ⚠️ Toggles work but **aren't saved**. Other rows are display only. Log Out works. |
| Salary distribution, Bill anomaly, Investigate electricity | ⚠️ Out of MVP scope. Still show **design example numbers** (148 DZD, +34.5%…), but are safe. |
| `DarnaUiKitShowcase` (`main.dart`) | ℹ️ Developer showcase of the UI kit. Not reachable from the app; used by `widget_test.dart`. |

**Known limitations:**
- No persistence (data resets on restart).
- No real authentication.
- Fixed "today" date.
- Bills don't roll over to next month after being paid.
- No expenses feature.
- English only.
- 437 hard-coded `Color(0x…)` values remain in screens (482 already use `DarnaColors`).

---

## 10. Housekeeping before the next commit

1. **Commit the branding work** (currently uncommitted):
   ```bash
   git add docs/branding android/app/src/main web ios/Runner macos/Runner/Assets.xcassets windows/runner linux/runner README.md
   git commit -m "feat: Darna app icon and name on all platforms; handover README"
   git push
   ```
   - The icon was generated from the app's own house mark. Replace `docs/branding/darna_app_icon.png` and the platform icons if the team designs an official logo.
   - On a phone, uninstall the old app first to see the new icon.
2. **Delete the stray test files** committed by mistake: `git rm scratchpad/test_hs.txt scratchpad/test_write.txt scratchpad/test_write2.txt`.
3. **Never commit** `build/`, `android/build/` or `.dart_tool/`.
4. **Open a pull request** from `manel` into `main` so the team can review and merge.

---

## 11. Roadmap to finish the project

### Step 1: finish the MVP submission (small)
- [ ] Take the **screenshots**. Run on an emulator or phone and capture each screen with `flutter screenshot -o docs/mvp/screenshots/NN-name.png`. Suggested set of 28:
  - Welcome, Login, Register, Forgot password
  - Home, Home reminders
  - All Bills, Overdue filter
  - Choose service, Add bill, Bill created
  - Bill details, Record payment, Bill paid, Edit bill
  - To-do, Create task, Task created, Calendar
  - Family Space, Invite, Invite code, Member details, Assign responsibility
  - Dashboard, Financial details
  - Profile, Edit Profile, Settings, Log-out dialog
- [ ] Zip the deliverable: `git archive --format=zip -o Darna_Screens_Implementation.zip HEAD lib assets test pubspec.yaml pubspec.lock analysis_options.yaml README.md`

### Step 2: finish the MVP scope (features still missing)
- [ ] **Expenses** (in the product scope; the `expenses` table already exists):
  - add an `Expense` model, plus `addExpense`, `expensesIn(month)` and `deleteExpense` in the store;
  - add an "Add expense" screen and a list;
  - feed the Dashboard "Monthly payments" card with expenses as well.
- [ ] **Internet** service: in scope, but missing from the `DarnaServiceType` enum, artwork and labels.
- [ ] **Bill rollover:** after a monthly bill is paid, move `dueDate` to the next cycle, or create the next occurrence.
- [ ] **Delete actions:** delete bill, delete task, revoke invite, remove member (role-aware).
- [ ] **Settings:** save toggles and the reminder time.
- [ ] Decide what to do with `BillDetailsPaymentScreen` and the salary/anomaly screens (keep as previews or remove).

### Step 3: connect the backend (Supabase)
1. **Supabase project:**
   - Create the project.
   - Apply `supabase/migrations/*.sql` in order.
   - Run `supabase/tests/rls_verification.sql`. **Fix the test first:** sections 5 and 6 catch `raise_exception`, which is also the type of the test's own "SECURITY FAILURE" error, so a real failure would be reported as PASS.
2. **Add `supabase_flutter`.** Initialise it in `main()`. Keep keys out of git (`--dart-define`).
3. **Add a migration (#5)** to close the gap between the app and the schema:

   | App field | Database today | Needed |
   |---|---|---|
   | `Bill.provider`, `Bill.reference` | — | add columns to `bills` |
   | `Bill.responsibleId` | — | `bills.responsible_id` → `household_members` |
   | `Bill.dueDate` | only on `bill_payments.due_date` | add a due day/date to `bills`, or generate the occurrence rows |
   | `Bill.totalInstallments/paidInstallments` | — | add columns, or an `installment_plans` table |
   | `Bill.service` (enum) | `bills.category` (free text) | add a CHECK or enum with the service values |
   | `Bill.recurrence` "Monthly" | `'none','monthly','quarterly','yearly'` | map the app values to lowercase |
   | `Payment.paidById`, `Payment.note` | — | add `paid_by`, `note` to `bill_payments` |
   | Bill status | stored `pending/paid/overdue` | the app *calculates* status; choose one source of truth |
   | `HouseholdTask.category` | — | add `tasks.category` |
   | `HouseholdTask.isDone` | `status` pending/in_progress/completed | map `isDone` ↔ `completed` |
   | `Member.phone` | — | add `profiles.phone` |
   | Invite name/email | invitations hold only the code and role | add `invitee_name`, `invitee_email` (optional) |
   | Code generation | done in the app | generate codes in SQL (`join_household_by_code` already redeems them) |

4. **Repositories.** Create one per area (auth/profile, household and members, bills and payments, tasks, expenses), and have the store call them instead of its in-memory lists:
   - keep the same public methods (§6);
   - make them `async`;
   - add loading and error states to the screens.
5. **Real auth:**
   - `signIn` / `register` / `signOut` → Supabase Auth (the profile is created by the existing trigger);
   - Forgot password → `resetPasswordForEmail`.
6. **Households:**
   - create a household after registering;
   - join one with an invite code (`join_household_by_code`);
   - choose between households if the user belongs to several.
7. **Replace the fixed "today"** (`DemoStore.today`) with `DateTime.now()`.

### Step 4: quality
- [ ] Replace the 437 hard-coded `Color(0x…)` values with `DarnaColors` tokens.
- [ ] Migrate `package:flutter/material.dart` → `material_ui` when the team is ready. It's the only analyzer notice.
- [ ] Add tests for every new repository, and integration tests against a Supabase test project.
- [ ] Optionally add Arabic and French (`flutter_localizations`), and dark mode.

---

## 12. Conventions for contributors

- **Read and write data only through the store.** Use `DarnaScope.of(context)` and store methods. Never put sample data inside a screen.
- **Navigation goes through `app_shell.dart`.** Screens only expose callbacks.
- **Use the UI kit:**
  - import `package:darna_app/widgets/widgets.dart`;
  - use `DarnaColors` for new colours;
  - use `formatDzd` / `formatShortDate` for display.
- **Assets:** only these folders are registered in `pubspec.yaml`:
  - `assets/icons/`
  - `assets/images/` (top level)
  - `assets/images/{welcome,home,all_bills,todo_list,salary}/`

  `assets/images/{bills,family,planner,profile}/` are **not** registered. Images there fail to load unless you add them.
- **Prevent overflows:** give long text `maxLines` + `TextOverflow.ellipsis`, or a `Wrap`. Tests run at phone width (430 px) and fail on overflow.
- **Before every commit:** `flutter analyze` (no new warnings) and `flutter test` (all green).
- **Windows PowerShell 5.1:** don't rewrite source files with `Get-Content`/`Set-Content`. They break UTF-8 characters such as `·` and `→`. Use your editor, or explicit UTF-8 .NET calls.

---

## 13. History of the work

| Commit / step | What happened |
|---|---|
| `5c6b382`, `947cdea` | Supabase schema, RLS and membership security (owner/admin/member, last-owner protection, single-use invite codes) |
| `1a8feb1`, `7d50377` | Flutter UI prototype from Figma: about 40 screens and the reusable UI kit, all with hard-coded example data. Many buttons did nothing, and 12 screens couldn't be reached. |
| `ad0f61d` *(this round)* | **Working MVP on demo data**, following [the plan](docs/plans/darna-mvp-demo.md): |
|  | • data layer (`DemoStore`, models, `DarnaScope`, formatters) |
|  | • auth (login/register/logout decide who "you" are) and an Edit Profile form |
|  | • bills: list, filters, search, add flow, details, history, payment, edit, anomaly alert |
|  | • to-do, create task, live planner calendar |
|  | • Family Space: members, invites with codes, member details, assign responsibility |
|  | • Dashboard and Financial details calculated from data |
|  | • Home: bell reminders, each service card opens its own service, household chip, calendar link |
|  | • out-of-scope screens made safe (no endless copies) |
|  | • **bugs fixed:** about 15 dead buttons; a crash on opening Assign Responsibility; PNGs loaded as SVG; references to missing images; text fields losing input on redraw; about 10 overflow spots; time zone "America/New_York" → "Africa/Algiers"; inconsistent amounts across screens |
|  | • 142 tests, including an end-to-end run of the whole app |
| *(uncommitted)* | App icon and the name "Darna" on all platforms; this README |
