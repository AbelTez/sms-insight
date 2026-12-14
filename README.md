# SMS Insight

**An offline-first Android app that turns Ethiopian bank and telecom SMS into a trustworthy financial record — and tells you you're overspending while there's still month left to do something about it.**

Built with Flutter, Drift/SQLite and a Kotlin `BroadcastReceiver`. No backend, no API keys, no machine-learning model. Nothing leaves the phone.

```
16,300 lines of Dart  ·  45 test files  ·  416 tests  ·  7 provider parsers  ·  10 schema versions
```

---

## The problem

In Ethiopia, your financial history already exists — scattered across hundreds of SMS from CBE, Telebirr, CBE Birr, Bank of Abyssinia, Dashen, Enat and Ethio Telecom. Every transfer, every debit, every airtime top-up is recorded in your inbox and then immediately lost in it.

Existing options all fail for a specific reason:

| Approach | Why it fails here |
|---|---|
| Manual budgeting apps | Require typing every transaction. Abandoned within weeks. |
| Bank apps | One bank each. No consolidated picture, and most require data. |
| Cloud SMS parsers | Your entire financial life uploaded to someone else's server. |

So: parse the SMS on-device. That sounds simple until you ask the question that defines the whole architecture —

> **If an app will tell me what I spent, how does it know the message it read was real?**

---

## The core insight: provenance before parsing

A text is not a fact. Anyone can type "You have received ETB 50,000.00" into a paste box, and a naïve parser will happily record it. Worse: a contact *saved as "CBE"* on the phone sends messages that look, to the naïve check, exactly like the bank's.

So the trust decision is made **before** parsing and is stored on the row forever:

```dart
/// How a message entered the app.
///
/// This is the basis of trust. Only a message delivered by the platform SMS
/// receiver carries sender metadata the app did not invent, so only that
/// source can feed history and analytics. Anything a person pasted or shared
/// is content without provenance: useful to inspect, never a record.
enum MessageSource {
  automaticReceiver,  // Android gave us the originating address
  manualImport,       // pasted — may be genuine, edited, or fabricated
  sharedIntent,       // shared in — body survives, address does not
}
```
<sub>Abridged: the real enum carries display labels and an `isTrustedForAnalytics` getter.</sub>

Two independent gates must both pass before a figure reaches your totals:

1. **`MessageSource.automaticReceiver`** — delivered by the platform, with an address the app did not invent.
2. **`ProviderConfidence.verifiedSender`** — that address matches a known short code for the provider, normalised (`251` prefix and trunk zero stripped) so `+251127`, `0127` and `127` are one sender.

Everything else is still parsed, still stored, still readable — it just cannot become a number anyone relies on. The paste screen inspects; it never records.

**Why this is the right call:** a financial app that is *sometimes* wrong about your balance is worse than one that admits it doesn't know. The provenance is stored rather than recomputed, so any record can be audited later for *why* it was trusted.

---

## Architecture

```
┌──────────────────────── Android (Kotlin, 361 lines) ──────────────────────┐
│  SmsReceiver  →  SmsStagingStore (SQLiteOpenHelper)  →  MethodChannel     │
│  Receives while the app is closed. Stages. Never parses.                  │
└───────────────────────────────────┬───────────────────────────────────────┘
                                    │  com.smsinsight.sms_insight/sms.v1
┌───────────────────────────────────▼───────────────────────────────────────┐
│  Ingestion      drain → fingerprint → classify → parse → persist          │
│  Parsing        ParserRegistry → 7 provider parsers + shared patterns     │
│  Domain         transactions · packages · categories · budget · advice    │
│  Data           Drift/SQLite, schema v10, background isolate, WAL         │
│  Presentation   Riverpod 3 + go_router, 16 feature modules                │
└───────────────────────────────────────────────────────────────────────────┘
```

**Staging on the native side is deliberate.** The receiver fires when the app is dead. Parsing there would mean a second parser implementation in Kotlin that drifts from the Dart one within a month. Instead Kotlin does one job — durably store the raw SMS — and Dart drains the queue on launch and resume. Staged rows are acknowledged *only after* they are stored, so a crash mid-import costs nothing.

### Parser design

Seven providers, one interface. Shared wordings (amounts, timestamps, references, account numbers, fees) live in a common `transaction_patterns` module; each parser owns only what makes its bank different.

A representative problem: **CBE Birr and CBE are different products from the same institution**, with different templates, different short codes and different semantics — one is a bank account, the other a mobile wallet. They are separate `ProviderType`s, not a shared parser with branches, because merging them would mean a balance from one appearing under the other.

Another: the Ethio Telecom balance message lists several bundles in one SMS, each with its own expiry. The parser originally read package *names* containing digits as balances — reporting six readings where there were two. Fixed by anchoring each reading to an immediately-following expiry phrase rather than scanning the line for numbers.

### Money and time

- **Money is integer minor units, never `double`.** A balance that drifts by a hundredth through binary rounding is not a balance.
- **Every optional column means "the provider did not state this"** — never zero. `null` fee and zero fee are different facts, and the UI says "Not stated" rather than inventing a figure.
- **Timestamps are stored UTC and rendered local.** An early bug parsed provider-local times as `DateTime.utc` and rendered without `.toLocal()` — two wrongs that nearly cancelled, which is how they survived review. Both fixed; tests pin a fixed clock.

---

## Engineering decisions worth defending

### 1. Deleting a message must not delete the money

Requirement: let the user clear out the archive without losing their history.

A plain `DELETE` could not do it. `transactions.message_id` cascades, so the figure would vanish with its receipt — exactly backwards for someone tidying an inbox. Worse, the row holds the **fingerprint that stops the platform re-importing the same SMS**; delete it and the message returns on the next resume.

Solution: **empty the body, keep the row.** The text is almost all of a row's weight, so the storage really is returned. What survives is a few short fields, the de-duplication fingerprint, and the anchor the transaction hangs on. The detail screen then says *"Original SMS was deleted"* rather than offering an empty panel — those figures can no longer be checked against their source, and that is worth knowing.

### 2. Migrations that assume version numbers will destroy user data

A migration once shipped that called `addColumn` for a column that a freshly-created table already had. SQLite raised *duplicate column name*, the whole migration rolled back, and the database was left unusable — producing a user-facing *"could not save that"* with no clue why.

Every migration step now **asks the database what is actually there**:

```dart
Future<void> _addColumnIfMissing(Migrator m, TableInfo table, GeneratedColumn column) async {
  final existing = await customSelect('PRAGMA table_info(${table.actualTableName})').get();
  if (existing.any((row) => row.data['name'] == column.name)) return;
  await m.addColumn(table, column);
}
```

The migration test builds **each historical schema's real shape** and upgrades it, for every version 1 → 10. It has since caught a second bug that unit tests structurally cannot: `createTable` does **not** create a table's indexes (a fresh install gets them from `createAll`), so upgraded databases lacked a `UNIQUE` constraint and an `ON CONFLICT` clause matched nothing. That failure would have worked perfectly on every new install and crashed for every existing user.

### 3. The screens got slower with every message received

Drift re-runs a query whenever a table it reads changes, so one incoming SMS re-ran all of them at once. The dashboard was the worst case: it loaded **every transaction ever recorded to display four**, recomputed period totals over all of them on each rebuild, then loaded every transaction *again* to find account balances.

| | Before | After |
|---|---|---|
| Dashboard recent list | entire history | `LIMIT 5` |
| Period totals | summed in Dart over all rows | `SUM(...) GROUP BY` in SQL |
| Account balances | second full scan | `ROW_NUMBER() OVER (PARTITION BY ...)` |
| Insights | entire history | month + previous, filtered in SQL |
| Lists | unbounded | 300 transactions / 200 messages |

The balance query is worth a note: a `MAX`-based version passed casually and failed under test. Providers batch messages stating the same timestamp, and `MAX` leaves SQLite free to return *any* row from the tie — silently dropping the arrival-time tiebreak the rest of the app orders by. Window function, not aggregate.

Rendering had the same shape of bug: the long lists built every row into a `Column` before the first frame. Both are slivers now. A regression test seeds 2,000 transactions and asserts that what each screen reads stays bounded as history grows.

### 4. Advice that refuses to speak

The app gives month-start financial advice with **no model and no network** — pure arithmetic over the user's own figures, every one checkable against the same month's breakdown on the same screen. For something whose job is to tell you you're overspending, a number you can verify beats a fluent paragraph you cannot.

What it *declines* to say is the design:

- **One month recorded → it says so and stops.** Every sentence it has is a comparison. Inventing one from a single month is how a feature like this stops being read by March.
- **A difference under 5% is "about the same"**, not a trend.
- **A category that spent nothing last month is "new this month"**, not "up 100%" — going from nothing to something is not a percentage.
- **The biggest riser is measured in birr, not percent.** A category that tripled from 20 birr is arithmetically dramatic and worth nobody's attention; one that rose by 2,000 is the answer.
- **Where much of the month was never categorised, the last line says so** — the rest describes only part of it.

Budget warnings are phrased in days, not percentages: *"Day 18 of the month, and the spending is at day 26."* That is a sentence someone can act on; "84% of your budget" is a statistic about the past. They fire **after every import** — which means moments after the money was spent, with no background job required, because the message that triggers the check *is* the spend.

### 5. Privacy as a default, not a setting

- **Amounts are covered on the dashboard at launch**, behind one eye in the header. A fixed six dots, not one per digit — dots that followed the length would announce whether a balance is in the hundreds or the hundred thousands.
- **Account and phone numbers are masked per value**, revealed one at a time; revealing one is not consent to reveal the next.
- **Notifications hide amounts by default.** A notification is readable by whoever is holding the phone, so the private option is the one that should not need choosing.
- **The app lock stores a salted SHA-256 hash**, compared in constant time, and the screen says plainly that a forgotten PIN cannot be recovered — offering to erase and start over rather than leaving someone tapping a screen that will never open.

---

## Testing

**416 tests across 45 files**, covering parsers against anonymised real templates, the read side, every migration path, notification policy, and widget flows end to end.

The tests have paid for themselves repeatedly — several of the bugs described above were found by a test, not on a device:

- The `MAX` tie-break that returned the wrong balance.
- The missing index on upgraded databases.
- The budget query counting only `outgoing`, which would have excluded every CBE debit and merchant payment — a limit measured against a fraction of the spending, reading "comfortable" right up to the overdraft.
- A destructive button whose label overflowed its row by 1.8dp at 420dp wide, and would have been worse on a 360dp phone.

And the one that taught the most: the **unlock button could not be tapped**. Tests passed because they ran on a 1,600dp-tall surface where everything fits. On a real 360×640 phone the focused text field opened the keyboard immediately, putting the button's bottom edge at 389dp with the keyboard starting at 340 — rendered *underneath* it, visible and un-tappable. The fix collapses the decoration when the keyboard is up; the test now asserts the button sits above it on a small screen.

Where a test guards a specific bug, reverting the fix is used to confirm the test actually fails. Two testing traps are documented in the shared harness because both **hang** the run rather than failing it: awaiting a database stream inside `testWidgets` (the clock belongs to the test) and leaving a screen mounted that holds a Drift subscription.

---

## Features

- **Automatic SMS ingestion** from 7 providers, with de-duplication and a durable native staging queue
- **Transactions** with provider, counterparty, fees, VAT, reported balance and the original SMS one tap away
- **Per-account balances**, attributed — never a single combined figure the user does not actually have
- **Telecom packages** with countdown to expiry, lapse alerts, and `*804#` refresh via `ACTION_CALL`
- **Categories** you teach once: long-press a transaction, file it, and the app offers to always file that counterparty there — then applies the rule to everything already stored
- **Monthly limit** with pace warnings at 50/80/100%
- **Month-start advice** built from the finished month
- **Insights**: spending by category with month-on-month comparison and an honest uncategorised line
- **App lock**, maskable amounts, dark theme, user-added message sources

## Stack

Flutter 3.50.1 · Dart 3.14 · Drift + SQLite (schema v10, background isolate, WAL) · Riverpod 3 · go_router · flutter_local_notifications · Kotlin (`BroadcastReceiver`, `SQLiteOpenHelper`, `MethodChannel`)

**Zero runtime network dependencies.** The release APK is 21 MB (arm64).

## Build

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter test                              # 416 tests
flutter build apk --release --split-per-abi
```

The app icon is generated rather than committed as untouchable artwork:

```bash
python3 tool/generate_launcher_icons.py   # adaptive, monochrome, notification, splash
```

## Known limitations

Stated rather than hidden, because an honest limitation is worth more than a quiet one:

- **Cash is invisible.** The app only knows what the banks and the telecom reported. Any advice describes bank-visible money alone.
- **Alerts are raised on launch and resume**, not by a background job. A package that lapses while the app is closed is announced the next time it is opened.
- **Not localised yet.** English only; Amharic is the next substantial piece of work.
- **Remark parsing is unverified.** The plumbing reads a labelled note from a message body, but which providers actually echo one has not been confirmed against real messages.
- **Release builds are signed with the debug key.** Fine for sideloading; a real signing config is required before any store release.

---

## Licence

Not yet licensed. © Abel Tezare.
