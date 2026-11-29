# Darna – Smart Household Management Application

Darna is a Flutter mobile app that helps Algerian households organize recurring bills, payments, shared tasks and family responsibilities in one place.

This README describes **where the project is now**: what the MVP does, how it is built, what changed in the latest round of work, and what is still left.

---



## 2. How to run it

```bash
flutter pub get
flutter run         
flutter test         # 142 tests
flutter analyze      
```

### Demo accounts (no password check; any password works)

| Log in with | You become |
|---|---|
| `maya.larbi@example.com` or `+213 555 0148` | Maya Larbi – Household owner |
| `omar.larbi@example.com` | Omar Larbi – Admin |
| `lina.larbi@example.com` | Lina Larbi – Member |
| any other email (e.g. `sara.k@x.dz`) | the household owner, named from the email ("Sara K") |
| **Register** with a name | the household owner, with the name you typed |

### The demo date is fixed

The demo data treats **today as 16 June 2026**, so screens and tests always show the same thing. Bills are due around that date: Gas is overdue on Jun 12, Electricity is due Jun 18, and so on.

### Demo household ("Larbi household")

| Bill | Amount | Due | Responsible | Status |
|---|---|---|---|---|
| Electricity (Sonelgaz) | 4,800 DZD | Jun 18 | Omar | Upcoming |
| Water (SEAAL) | 1,600 DZD | Jun 20 | Maya | Upcoming |
| Gas (Sonelgaz) | 2,100 DZD | Jun 12 | Omar | **Overdue** |
| Rent | 35,000 DZD | Jun 1 | Maya | Paid |
| Housing installments (AADL) | 12,500 DZD | Jun 28 | Maya | Upcoming (36 of 120 paid) |

There are also payments for March to May, so screens can show history and averages, and 5 tasks: 3 open and 2 done.

---

## 3. What works now (use cases)

| Area | What a user can do |
|---|---|
| **Auth** | Welcome → Register / Log in / Forgot password. Logging in decides who "you" are. Log Out (Settings) asks for confirmation and returns to Welcome. |
| **Home** | Greeting with your name. A "Next up" card shows the next unpaid bill. Each service card opens that service. A bell shows reminders (overdue bills, bills due this week, today's tasks). Quick access buttons. A "Don't forget" card shows the next task. |
| **Bills** | All Bills list with status filters (All, Upcoming, Paid, Overdue), search, and a monthly summary. **Add a bill** (choose service → form → confirmation). **Bill details** with real payment history, a 3-month average, a "Worth a look" alert when a bill is ≥15% above its average, and installment progress. **Record a payment** (amount, date, who paid, note). **Edit a bill**. |
| **Planner** | To-do list (Today, Upcoming, Completed; "Everyone" or "Mine"). Tick a task to complete it; untick to reopen. **Create task** (title, type, date, assignee, notes). **Calendar**: month view with dots on busy days, a list for the selected day, and "Coming up". |
| **Family Space** | Members with roles; pending invites show their code. A weekly overview. Who handles which bill. Shared tasks you can tick off. **Invite a member** (validated; generates a single-use `DARNA-XXXX` code). **Member details** (their bills, tasks and totals). **Assign a responsibility**: hand a bill to someone, or create a purchase or task for them. |
| **Dashboard** | Remaining to record, paid and unpaid amounts, % recorded as paid, monthly payment bars (last 3 months), housing installment progress, and next due dates. **Financial details** groups bills by type with totals, and lists this month's recorded payments. |
| **Profile** | Real name, role, email and phone. **Edit Profile** form (validated). Household card. Settings. Help & support. |
| **Out of MVP scope** | Salary distribution and bill-anomaly screens can be opened safely. Their "edit" actions say "coming after the MVP". |

Every action updates the whole app at once. For example, recording a payment updates Bill details, All Bills, Home, the Dashboard, the Calendar and Family Space.

---

## 4. How it is built

No new packages were added. State lives in one in-memory store that the whole widget tree can read.

```
lib/
├─ main.dart                 App entry; auth routes (welcome/login/register/forgot) → AppShell
├─ core/
│  ├─ format.dart            NEW: formatDzd ("4,800 DZD"), dates, parseAmount, service labels/icons
│  ├─ theme/                 DarnaColors tokens + DarnaTheme (unchanged)
│  └─ user/darna_user.dart   Signed-in user value
├─ data/                     NEW
│  ├─ models.dart            Member, Bill, Payment, HouseholdTask, MonthSummary, BillStatus …
│  ├─ demo_store.dart        DemoStore (ChangeNotifier): seeded data + every action
│  └─ darna_scope.dart       DarnaScope (InheritedNotifier): DarnaScope.of(context) → store
├─ screens/
│  ├─ app_shell.dart         5-tab shell + ALL navigation between screens
│  └─ auth/ bills/ dashboard/ family/ home/ planner/ profile/ salary/
└─ widgets/                  Reusable UI kit (import widgets.dart)
```

**The rule every screen follows:**
- **Reading data:** screens get it with `DarnaScope.of(context)`. Nothing is hard-coded .
- **Changing data:** buttons call store methods, such as `addBill`, `recordPayment`, `updateBill`, `addTask`, `toggleTask`, `inviteMember`, `signIn`, `register`, `signOut` and `updateProfile`.
- **Keeping screens current:** the store notifies listeners after every change, so all screens rebuild by themselves.
- **Navigation:** screens never navigate on their own. They expose callbacks (`onBillTap`, `onSaveBill`, …), and `app_shell.dart` decides where each one goes.

> When the backend is added later, `DemoStore` is the single place to replace with Supabase-backed repositories. The screens shouldn't need to change.

---

## 5. What was done in this round of work

The starting point was a large UI prototype: about 40 screens from Figma, all showing hard-coded example data, many buttons with no action, and 12 screens that couldn't be reached at all. The work followed the plan in [`docs/superpowers/plans/2026-11-29-darna-mvp-demo.md`](docs/superpowers/plans/2026-11-29-darna-mvp-demo.md).

| # | Work | Result |
|---|---|---|
| 1 | Demo data layer | `DemoStore`, models, `DarnaScope`, formatters; one consistent dummy household |
| 2 | Login, register, logout, profile | Logging in decides who you are; the name shows everywhere; Edit Profile form; Log Out with confirmation |
| 3 | All Bills + Home cards | Real list, working filters and search, summary card, "Next up" card |
| 4 | Add-bill flow | Choose service → Add bill (validated) → Bill created. Connected 3 screens that were unreachable. |
| 5 | Bill details / payment / edit | Real history, average, anomaly alert, installments; record a payment; edit a bill |
| 6 | To-do + create task | Real tasks, tick and untick, "Mine" filter, create task, Home reminder |
| – | Planner calendar | Now live: month navigation, activity dots, day list, "Coming up" |
| 7 | Family Space | Members list, invites with codes, member details, assign responsibility |
| 8 | Dashboard + Financial details | Every figure calculated (removed values like "712340990 DZD" and "3100ZD") |
| – | Home header | Bell reminders, household chip → Family, "Planner →" → calendar, each service card opens its own service |
| 9 | Out-of-scope screens + full-app test | Salary no longer opens endless copies of itself; one test walks the whole app |

### Bugs fixed along the way

These were found while connecting the screens.

- **Buttons that did nothing**:
  - Save Bill
  - Confirm payment record
  - Save changes
  - Create Task (only its text was tappable)
  - Send Invitation
  - Confirm assignment
  - Assign another responsibility
  - Log Out
  - Help & support
  - every button on the Bill Created and Task Created screens
  - All Bills "+"
  - the Home bell and household chip
- **A crash:** Assign Responsibility crashed when opened, because its filter tabs used `Expanded` inside a `Column`.
- **Endless loop:** the Salary "edit" buttons kept opening new copies of the same screen.
- **Broken images:**
  - Several PNG pictures were loaded with the SVG loader.
  - `assets/images/member_avatar.png` doesn't exist.
  - The folders `assets/images/{bills,family,planner,profile}/` aren't registered in `pubspec.yaml`, so they're avoided.
- **Forms losing input:** some text fields lost what you typed on every redraw.
- **Text running off the screen** (fixed so it now wraps or shortens with "…"):
  - status badge
  - Home cards
  - Bill details
  - anomaly screen
  - calendar legend
  - Family "This week" header
  - Salary header
  - Welcome header on phone-width screens
- **Wrong or fake content:**
  - the time zone said "America/New_York" (now "Africa/Algiers")
  - the login heading always said "Welcome back Nour"
  - Home said "Nour  household" and always greeted "Maya"
  - inconsistent amounts across screens (148 DZD vs 14800 DZD)

### Decisions to be aware of

- **"Monthly spending" is now "Monthly payments".** There is no expenses feature yet, so the Dashboard shows recorded payments instead of invented grocery figures.
- **Salary is labelled "Preview · after MVP"** in Financial Details, because salary planning is out of scope.
- **Registering doesn't create a new household.** The new account takes over the owner's place in the demo household.
- **"Worth a look" threshold:** a bill must be ≥15% above its recent 3-month average to trigger the alert.
- **Removed fields:** Edit Bill no longer has "Expected" and "Reminder", and Assign Responsibility no longer has "Reminder", because the app stores none of that.
- **New Members section:** Family Space got a members list, because the header only fits 3 names.

---

## 6. Tests

Run with `flutter test`; all **142 pass**. They live in `test/`:

| File | Covers |
|---|---|
| `data/demo_store_test.dart` | every store action and calculation (totals, statuses, auth, invites, tasks…) |
| `core/format_test.dart` | money/date formatting, amount parsing |
| `flows/auth_flow_test.dart` | login as different users, register, logout→login, edit profile |
| `flows/bills_list_test.dart`, `add_bill_test.dart`, `bill_details_test.dart` | bills: list, filters, search, add, pay, edit, invalid input |
| `flows/tasks_test.dart`, `planner_calendar_test.dart` | to-do, create task, calendar |
| `flows/family_test.dart` | members, invite, member details, assign |
| `flows/dashboard_test.dart` | dashboard and financial details numbers |
| `flows/home_services_test.dart`, `home_header_test.dart` | Home service cards, bell, chip, links |
| `flows/smoke_test.dart` | **whole app end to end** on a phone-sized screen, out-of-scope screens, logout |
| `widget_test.dart` | original auth navigation + UI kit showcase |

The tests also check invalid input, for example amounts like `""`, `abc`, `0` and `-5`, empty titles, bad emails, and long names that must not run off the screen.

---


## 8. Technologies

Flutter · Dart (SDK ^3.13.7) · `flutter_svg` · `google_fonts` (Manrope) · Supabase/PostgreSQL schema in `supabase/` (prepared for a later phase, not yet used by the app).
