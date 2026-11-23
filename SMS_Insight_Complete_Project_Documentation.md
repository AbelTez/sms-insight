# SMS Insight
## Complete Product, UX, Technical, Compliance, and Business Documentation

**Document type:** Product Requirements Document (PRD) + Software Requirements Specification (SRS) + UX specification + Technical Design Document (TDD) + Go-to-market and business plan  
**Product name:** SMS Insight *(working name; conduct trademark and Play Store name checks before launch)*  
**Platform:** Android  
**Client framework:** Flutter  
**Native integration:** Kotlin  
**Primary market:** Ethiopia  
**Initial providers:** Commercial Bank of Ethiopia (CBE), Telebirr, Ethio Telecom  
**Architecture:** Local-first, offline-capable, rule-based parsing  
**Document status:** Initial baseline for product discovery and MVP implementation  
**Version:** 1.0  
**Prepared:** 22 November 2026

---

# 1. Executive Summary

SMS Insight is an Android application that converts supported financial and telecom SMS messages into concise, structured, searchable information.

In Ethiopia, banks, mobile-money providers, and telecom operators send transaction receipts, account balances, package balances, expiry notices, recharge confirmations, and security alerts as SMS messages. These messages often contain long paragraphs, repeated information, and several values that are difficult to interpret quickly.

SMS Insight aims to make the important information immediately understandable:

- Who sent or received money?
- How much was transferred or debited?
- What fees and taxes were charged?
- What is the reported balance?
- How much internet, calling time, or SMS allowance remains?
- When does a package or resource expire?
- Which messages require attention?

The MVP will use deterministic, provider-specific parsing rules rather than AI. Processing and storage will happen on the device. The application will not require a cloud backend or user account for its initial release.

**Important product and distribution constraint:** Google Play places strict restrictions on SMS permissions. A companion application that reads SMS while another app remains the default SMS handler may not qualify for `READ_SMS` or `RECEIVE_SMS`. Under the current published policy, SMS permissions are generally restricted to apps that are actively registered as the default SMS or Assistant handler, subject to policy review. This is a major product decision, not a minor implementation detail. The team must choose a compliant ingestion strategy before building the production SMS receiver. See [Google Play SMS and Call Log permissions policy](https://support.google.com/googleplay/android-developer/answer/10208820).

---

# 2. Product Vision and Goals

## 2.1 Vision

Make financial and telecom messages understandable at a glance, without requiring users to read long SMS paragraphs or manually calculate transaction costs and remaining resources.

## 2.2 Problem statement

Users receive important information in SMS, but the information is fragmented across messages and providers. Long messages create friction when users need to make a quick decision. This is particularly relevant to people who are busy, driving, working, or managing multiple accounts and packages.

Examples of information that should be extracted:

- Transaction direction: money received, money sent, account debit, payment, refund, or reversal.
- Amount, fee, tax, and total debit where stated.
- Sender or recipient and masked phone number where present.
- Provider transaction reference.
- Transaction date and time.
- Balance reported by the provider.
- Telecom resource type, remaining quantity, unit, and expiry date.

## 2.3 Product goals

1. Reduce the time needed to understand supported SMS messages.
2. Present financial transactions consistently across providers.
3. Show telecom package resources and expiry information in one place.
4. Preserve original messages so users can verify extracted information.
5. Work offline and keep user data on the device in the MVP.
6. Avoid inventing information when a message is incomplete or unfamiliar.
7. Provide reliable, testable parsing for supported message templates.
8. Build a maintainable architecture that allows additional providers and message formats to be added.

## 2.4 Non-goals for the MVP

- Sending SMS or replacing the user's full messaging experience.
- Making payments, initiating transfers, or controlling bank/mobile-money accounts.
- Connecting directly to bank, Telebirr, or telecom APIs.
- Providing financial advice, credit scoring, or investment recommendations.
- Predicting future spending using machine learning.
- Cloud synchronization, multi-device sync, or web dashboard.
- AI-based interpretation of arbitrary SMS.
- Reading contacts or call logs.
- Guaranteeing support for every message template or every provider.
- Acting as an official representative of any bank, mobile-money provider, or telecom operator.

## 2.5 Product principles

- **Accuracy over coverage:** an unknown message is better left unparsed than incorrectly interpreted.
- **Privacy by default:** keep data local unless the user explicitly chooses an optional future sync feature.
- **Explainability:** show the original SMS and make extracted fields inspectable.
- **Graceful partial results:** show known fields while clearly marking missing or uncertain fields.
- **Low cognitive load:** prioritize amount, direction, resource remaining, and expiry.
- **Provider-specific logic:** do not use one giant parser for all providers.
- **Idempotency:** processing the same SMS more than once must not create duplicate records.

---

# 3. Users and Use Cases

## 3.1 Primary user groups

### A. Everyday banking and mobile-money users
Need to understand incoming and outgoing transfers, fees, taxes, and balances without repeatedly opening long SMS messages.

### B. Drivers, merchants, and busy workers
Need quick, glanceable summaries. Notifications must be concise and lock-screen privacy must be configurable.

### C. Prepaid telecom users
Need to monitor data, voice, and SMS resources and understand which resource expires first.

### D. Small business operators
May use transaction history to review receipts and payments. The MVP is not an accounting system and must not be marketed as one.

## 3.2 Core user stories

- As a user, I want an incoming transfer SMS to become a clear “Money received” record.
- As a user, I want to see the sender, amount, date, provider, and reported balance.
- As a user, I want fees and taxes displayed separately from the transfer amount.
- As a user, I want outgoing transfers distinguished from account debits and purchases.
- As a user, I want multiple telecom resources in one long message extracted as separate resource balances.
- As a user, I want to see expiry dates for internet, voice, and SMS resources.
- As a user, I want to search and filter my transaction history.
- As a user, I want to compare a parsed record with its original SMS.
- As a user, I want to delete stored messages and all derived records.
- As a user, I want the app to explain why a message could not be parsed.
- As a user, I want to choose whether notification previews reveal financial details.

## 3.3 MVP acceptance outcomes

The MVP is acceptable when:

1. The parser correctly handles the approved, redacted fixture set for the three initial providers.
2. A message can produce a transaction, multiple package resource observations, an alert, or an unrecognized record.
3. Duplicate ingestion does not create duplicate transactions or alerts.
4. Original SMS content remains available for verification until the user deletes it.
5. Parsing and dashboard functionality work without network access.
6. The application handles permission denial and unsupported ingestion methods clearly.
7. No transaction amount, fee, balance, or expiry is fabricated.
8. Automated tests cover supported templates, malformed messages, partial messages, and duplicates.
9. The distribution strategy has been reviewed against current Google Play policy before requesting restricted permissions.

---

# 4. Product Scope and Feature Requirements

## 4.1 MVP feature matrix

| Feature | MVP | Notes |
|---|---:|---|
| CBE transaction parsing | Yes | Incoming, outgoing, account debit templates |
| Telebirr transaction parsing | Yes | Incoming/outgoing transfer and supported payment templates |
| Ethio Telecom package parsing | Yes | Resource balance, purchase, expiry, exhaustion |
| Original SMS archive | Yes | Local storage |
| Financial dashboard | Yes | Received, sent/debited, recent activity |
| Telecom dashboard | Yes | Resource quantity and expiry |
| Important alerts | Yes | Local notifications and in-app alert center |
| Search and filters | Yes | Provider, date, direction, amount, category |
| Manual SMS paste/import for testing | Yes | Also useful as a fallback ingestion mode |
| Automatic SMS reception | Conditional | Depends on Play policy and selected distribution/handler strategy |
| Notification-listener ingestion | Research / optional | Must be assessed for reliability, user consent, and policy; not a guaranteed substitute for SMS permission |
| Cloud sync | No | Future, opt-in only |
| AI parsing | No | Not required for MVP |
| Budgeting and accounting | No | Future scope, only after validated demand |

## 4.2 Functional requirements

### FR-01: Message ingestion
The system shall accept SMS content from an approved ingestion mechanism. It shall record the source, received timestamp, sender/origin address when available, and raw body.

### FR-02: Message normalization
The system shall normalize line endings, repeated whitespace, Unicode punctuation where safe, and common formatting differences without changing the stored original body.

### FR-03: Provider identification
The system shall identify supported providers using sender metadata and/or known message patterns. Provider identification must not rely on a single fragile substring.

### FR-04: Message classification
The system shall classify messages into financial, telecom, security, promotional, general, or unknown categories.

### FR-05: Parsing
The system shall route a supported message to the relevant provider-specific parser and return a typed parse result.

### FR-06: Validation
The system shall validate required fields, dates, numeric values, units, and internal consistency before creating structured records.

### FR-07: Partial parsing
The system shall retain valid extracted fields and mark the result as partial when required information is missing or uncertain.

### FR-08: Persistence
The system shall store the original message and all derived records locally. Message and derived-record writes should be atomic within the application database.

### FR-09: Deduplication
The system shall identify duplicate messages and prevent duplicate derived transactions, observations, or alerts.

### FR-10: Financial history
The system shall display transactions with direction, provider, amount, date, counterparty, fees/taxes, and reported balance where available.

### FR-11: Telecom resources
The system shall display resource balances by resource type and unit, along with observation and expiry timestamps when known.

### FR-12: Alerts
The system shall create in-app alerts and supported Android notifications for important events.

### FR-13: Privacy controls
The system shall allow users to hide sensitive details from notification previews.

### FR-14: Data deletion
The system shall allow users to delete individual messages and associated derived data, and to clear all local application data.

### FR-15: Auditability
The system shall allow a user to open a structured record and inspect the original message from which it was derived.

---

# 5. Information Architecture and Navigation

## 5.1 Primary navigation

Recommended bottom navigation:

1. **Home**
2. **Transactions**
3. **Packages**
4. **Alerts**
5. **Settings**

The original SMS archive can be accessed from a secondary “Messages” view under Settings or from a dashboard link. Avoid adding too many top-level destinations.

## 5.2 Navigation map

```text
App
├── Onboarding
│   ├── Welcome
│   ├── What the app does
│   ├── Privacy explanation
│   ├── Ingestion method / permission explanation
│   └── Initial setup complete
├── Home
│   ├── Financial summary
│   ├── Telecom resource summary
│   ├── Recent activity
│   └── Important alerts
├── Transactions
│   ├── Transaction list
│   ├── Filters and search
│   └── Transaction detail
│       ├── Parsed fields
│       └── Original SMS
├── Packages
│   ├── Resource overview
│   ├── Resource detail/history
│   └── Package event detail
├── Alerts
│   ├── Alert list
│   └── Alert detail
├── Messages
│   ├── All messages
│   ├── Unrecognized messages
│   └── Message detail
├── Settings
│   ├── Privacy and security
│   ├── Notifications
│   ├── Providers
│   ├── Data management
│   ├── Permissions and ingestion
│   ├── About
│   └── Privacy policy
└── Manual Import
    ├── Paste SMS
    └── Parse preview / confirm
```

---

# 6. UI/UX Specification

## 6.1 UX principles

- Use a calm, trustworthy financial utility visual language.
- Prioritize information hierarchy over decoration.
- Use consistent labels and number formatting.
- Use color as a secondary signal; never rely on color alone.
- Avoid dense tables on small screens.
- Make important information readable at a glance.
- Keep the original message one tap away.
- Never imply that a parsed value is guaranteed to be correct; provide a clear source trail.
- Provide accessibility labels, scalable text, adequate touch targets, and sufficient contrast.

## 6.2 Visual direction

Suggested direction:

- **Style:** minimal, modern, utility-first.
- **Surface:** neutral background with clear cards and restrained elevation.
- **Typography:** readable sans-serif; large numeric values for amounts and resource balances.
- **Color semantics:** green or teal for received/positive events; red for outgoing/debit or critical issues; amber for warnings; neutral grey for metadata. Include text labels and icons so color is not the only indicator.
- **Density:** moderate spacing; avoid tiny fonts to fit more content.
- **Theme:** support light and dark themes.
- **Localization:** prepare for English and Amharic; consider Tigrinya later. Use locale-aware dates and numbers, while preserving the original SMS text.

## 6.3 Screen specifications

### Screen A: Onboarding

**Purpose:** Explain the app and establish informed consent.

Content:
- Product name and one-sentence value proposition.
- Supported providers and message types.
- Explanation that the app processes financial and telecom message content.
- Clear statement of local storage behavior.
- Explanation of the selected ingestion method and its limitations.
- Privacy policy and contact link.

Do not request sensitive permissions immediately on launch without context. Request only permissions needed for a feature, after explaining the feature and data use.

### Screen B: Home dashboard

Recommended content order:

1. Greeting/date or concise app title.
2. Financial summary card:
   - Received total for selected period.
   - Sent/debited total for selected period.
   - Optional net flow only if the calculation is clearly defined.
3. Telecom resource cards:
   - Internet remaining.
   - Voice minutes remaining.
   - SMS remaining.
   - Earliest known expiry.
4. Recent transactions.
5. Important alerts.
6. Quick actions: view all transactions, view packages, import SMS.

Do not label the latest SMS balance as a verified live account balance. It is the latest balance reported in a message.

### Screen C: Transactions list

Each list item should show:
- Direction icon and explicit label.
- Counterparty or a neutral fallback such as “Unknown counterparty”.
- Amount and currency.
- Provider.
- Date/time.
- Fee indicator if fee information is present.

Filters:
- All / Received / Sent / Debit / Payment / Refund.
- Provider.
- Date range.
- Amount range.
- Search counterparty or reference.

### Screen D: Transaction detail

Display:
- Transaction type and amount.
- Counterparty.
- Provider.
- Transaction date and time.
- Service fee.
- VAT/tax.
- Other charges.
- Total debit, only if supported by the message or safely calculated from validated components.
- Reported balance.
- Transaction reference.
- Parsing status.
- “View original SMS”.

Important: distinguish the transferred amount from the total amount debited. Do not add fees to a transfer amount and label the result as a total unless the message semantics support that calculation.

### Screen E: Packages dashboard

Show each resource independently:
- Internet: remaining amount + MB/GB.
- Voice: remaining minutes.
- SMS: remaining messages.
- Night or special bundles as separate resource types.
- Expiry timestamp, when present.
- Last observed timestamp.

Do not combine balances from different package instances merely because they have the same name. A balance message can refer to several bundles with different expiries.

### Screen F: Resource detail

Display:
- Resource type and unit.
- Latest observed remaining amount.
- Observation time.
- Expiry time.
- History of observations.
- Related package name, only when reliably identified.
- Original message source.

Avoid implying real-time consumption tracking. The app only knows what the provider's SMS reports.

### Screen G: Alerts

Alert types:
- Transaction received.
- Transaction sent/debit.
- Package nearing expiry.
- Package expired.
- Resource exhausted.
- Low balance, if explicitly reported.
- Security alert.

Controls:
- Mark read/unread.
- Filter by severity/type.
- Configure notification behavior.
- Open the source message.

### Screen H: Messages archive

Show:
- Sender.
- Received timestamp.
- Provider classification.
- Parse status.
- Category.
- Search.

Unrecognized messages must remain available and must not be silently discarded.

### Screen I: Settings

Sections:
- Privacy and security.
- Notification preview privacy.
- Notification categories and quiet hours.
- Provider support.
- Ingestion status and permissions.
- Export data (future; if included, define secure format and user action).
- Delete selected records.
- Clear all local data.
- Privacy policy.
- App version and support contact.

## 6.4 Notification UX

Examples:

- `Money received · ETB 600 · CBE`
- `Money sent · ETB 30 · Telebirr`
- `Internet balance updated · 1,229 MB remaining`
- `Package expires soon · Voice bundle`
- `Transaction message needs review`

Notification rules:
- Notify immediately for important financial transactions if enabled.
- Consolidate repeated telecom balance updates to avoid notification spam.
- Suppress promotional messages by default.
- Allow users to hide amount, counterparty, and balance on the lock screen.
- Notification text must not expose more information than the user's privacy setting allows.
- Never claim that a transaction was successful unless the source message explicitly confirms it.

---

# 7. Technical Architecture

## 7.1 Architecture overview

The system is a local-first Flutter application with a Kotlin Android integration layer.

```text
                 ANDROID DEVICE
┌────────────────────────────────────────────────────────────┐
│ SMS / Approved Message Source                               │
│          │                                                   │
│          ▼                                                   │
│ Kotlin ingestion adapter                                    │
│          │                                                   │
│          ▼                                                   │
│ Durable native staging queue (if required by chosen design) │
│          │                                                   │
│          ▼                                                   │
│ MethodChannel / background processing bridge                │
│          │                                                   │
│          ▼                                                   │
│ Flutter application                                         │
│  ┌──────────────────────────────────────────────────────┐   │
│  │ Ingestion repository                                 │   │
│  │       ↓                                              │   │
│  │ Normalization → Provider identification              │   │
│  │       ↓                                              │   │
│  │ Classification → Parser registry                    │   │
│  │       ↓                                              │   │
│  │ Provider-specific parsers                            │   │
│  │       ↓                                              │   │
│  │ Validation → Deduplication                           │   │
│  │       ↓                                              │   │
│  │ Domain services                                      │   │
│  │       ↓                                              │   │
│  │ Drift repositories → SQLite                          │   │
│  │       ↓                                              │   │
│  │ Notification policy → Android notifications         │   │
│  │       ↓                                              │   │
│  │ Riverpod state → Flutter UI                          │   │
│  └──────────────────────────────────────────────────────┘   │
└────────────────────────────────────────────────────────────┘
```

## 7.2 Architectural layers

### Presentation
Flutter screens, reusable widgets, navigation, accessibility, and Riverpod providers.

### Application
Use cases and orchestration:
- Ingest message.
- Parse message.
- Record transaction.
- Record package balance.
- Generate alert.
- Delete message and derived records.
- Reprocess message after parser upgrades.

### Domain
Pure Dart entities, value objects, parser contracts, validation rules, and business logic. This layer must not depend on Flutter widgets, Android APIs, or Drift.

### Data
Drift database, repositories, mappers, migrations, and persistence implementation.

### Platform
Kotlin components for Android-specific ingestion, notification integration, and communication with Flutter.

## 7.3 Technology choices

| Area | Choice | Reason |
|---|---|---|
| Mobile UI | Flutter | Cross-platform-capable UI toolkit; Android-first product |
| Native Android | Kotlin | Android platform APIs and lifecycle integration |
| State management | Riverpod | Explicit dependency/state management |
| Routing | go_router | Declarative navigation |
| Local database | Drift + SQLite | Typed SQL access, migrations, reactive queries |
| Notifications | flutter_local_notifications plus native support as needed | Local notifications |
| IDs | UUID | Stable record identifiers |
| Parsing | Dart regular expressions + deterministic validation | Testable, explainable, offline |
| Communication | MethodChannel / EventChannel where appropriate | Flutter-native boundary |
| Tests | flutter_test, unit tests, integration tests | Parser and app validation |

Suggested dependencies (confirm current compatible versions before adding):

```bash
flutter pub add flutter_riverpod
flutter pub add go_router
flutter pub add drift
flutter pub add drift_flutter
flutter pub add flutter_local_notifications
flutter pub add path
flutter pub add uuid

flutter pub add --dev drift_dev
flutter pub add --dev build_runner
```

## 7.4 Suggested project structure

```text
sms_insight/
├── android/
│   └── app/src/main/
│       ├── AndroidManifest.xml
│       └── kotlin/com/example/sms_insight/
│           ├── MainActivity.kt
│           ├── sms/
│           │   ├── SmsReceiver.kt
│           │   ├── SmsInboxStore.kt
│           │   ├── SmsBackgroundWorker.kt
│           │   └── SmsMessageMapper.kt
│           └── notifications/
│               └── NotificationBridge.kt
├── lib/
│   ├── main.dart
│   ├── app.dart
│   ├── core/
│   │   ├── database/
│   │   │   ├── app_database.dart
│   │   │   ├── tables/
│   │   │   └── migrations/
│   │   ├── constants/
│   │   ├── errors/
│   │   ├── permissions/
│   │   └── utils/
│   ├── features/
│   │   ├── ingestion/
│   │   │   ├── data/
│   │   │   ├── domain/
│   │   │   └── presentation/
│   │   ├── parsing/
│   │   │   ├── data/
│   │   │   └── domain/
│   │   │       ├── parser.dart
│   │   │       ├── parser_registry.dart
│   │   │       ├── parser_result.dart
│   │   │       ├── message_classifier.dart
│   │   │       └── parsers/
│   │   │           ├── cbe/
│   │   │           ├── telebirr/
│   │   │           └── ethio_telecom/
│   │   ├── transactions/
│   │   │   ├── data/
│   │   │   ├── domain/
│   │   │   └── presentation/
│   │   ├── packages/
│   │   │   ├── data/
│   │   │   ├── domain/
│   │   │   └── presentation/
│   │   ├── alerts/
│   │   │   ├── data/
│   │   │   ├── domain/
│   │   │   └── presentation/
│   │   ├── messages/
│   │   │   ├── data/
│   │   │   ├── domain/
│   │   │   └── presentation/
│   │   └── dashboard/
│   │       └── presentation/
│   ├── routing/
│   └── shared/
│       ├── theme/
│       └── widgets/
├── test/
│   ├── fixtures/
│   │   ├── cbe/
│   │   ├── telebirr/
│   │   └── ethio_telecom/
│   ├── parsing/
│   ├── transactions/
│   └── packages/
├── integration_test/
├── docs/
└── pubspec.yaml
```

This is a recommended baseline, not a requirement to create every folder on day one. Start with the smallest structure needed for the first parser and expand as features are implemented.

---

# 8. Android SMS Ingestion and Background Processing

## 8.1 The critical policy decision

The product concept depends on receiving or reading financial and telecom SMS. Android technically exposes SMS-related APIs, but technical capability does not automatically mean Google Play distribution is permitted.

Google Play's published SMS permissions policy restricts permissions including:
- `READ_SMS`
- `RECEIVE_SMS`
- `RECEIVE_MMS`
- `RECEIVE_WAP_PUSH`
- `SEND_SMS`
- `WRITE_SMS`

The current policy generally requires an app to be actively registered as the default SMS or Assistant handler before requesting the relevant SMS permissions. The use must be essential to the declared core functionality and remains subject to Play review. Do not assume that a financial-SMS companion app qualifies for an exception. Review the current policy and obtain a policy decision before implementing the permission flow.

Official policy: https://support.google.com/googleplay/android-developer/answer/10208820

## 8.2 Product strategy options

### Option A: Become a default SMS application
The app would need to implement the expected SMS-handler experience and qualify under Google Play policy. This is a significant expansion of scope. It may require inbox/conversation UX, sending/replying behavior, default-handler role handling, and additional quality and security work.

**Advantages**
- More direct integration with SMS APIs.
- A clearer policy route if the app genuinely meets default SMS handler requirements.

**Disadvantages**
- Much larger product scope.
- Users may not want to replace their current SMS app.
- More testing, edge cases, and user expectations.
- Approval is not guaranteed.

### Option B: Manual import / paste / share-to-app
Users can paste or share a message into SMS Insight. The parser still provides value without broad SMS permissions.

**Advantages**
- Lowest policy and technical risk.
- Allows the parsing engine and UX to be built immediately.
- Useful for an MVP and early user validation.

**Disadvantages**
- Not fully automatic.
- More user interaction is required.

### Option C: Notification-listener-based ingestion research
A user may grant notification access to a notification listener service. This can sometimes observe message previews posted by another messaging app, but it is not equivalent to full SMS access.

Limitations include:
- Message preview may be truncated or hidden.
- Notifications may be disabled or grouped.
- The SMS app may not expose complete message content.
- Device/OEM behavior differs.
- User must explicitly grant notification access.
- It must be reviewed against Google Play policy and privacy requirements.
- It must not be presented as a guaranteed policy workaround.

Treat this as a research spike, not as the assumed production architecture.

### Recommended approach
Build and validate the parser, data model, and UI using manual import and redacted fixtures first. In parallel, investigate whether the product can legitimately qualify as a default SMS or Assistant handler, and test the notification-listener alternative. Do not make automatic SMS reception a release promise until the policy and device behavior are validated.

## 8.3 Native receiver design if approved

If the chosen distribution path legitimately allows SMS receiver integration:

1. Android receives the broadcast.
2. Kotlin decodes the SMS PDUs, including multipart messages.
3. The receiver performs minimal work.
4. The message is durably staged before the receiver finishes.
5. A background task or supported processing path handles the staged message.
6. Flutter parsing and persistence are invoked through a robust architecture.
7. The staging record is marked imported only after successful persistence.
8. Retry safely if the app process is killed or database write fails.

Android's `Telephony.Sms.Intents.getMessagesFromIntent()` is the platform API commonly used to extract SMS messages from the received intent. Refer to the official Android telephony API documentation: https://developer.android.com/reference/android/provider/Telephony.Sms.Intents

## 8.4 Background reliability

Do not assume a Flutter callback will execute simply because an SMS broadcast arrived. Android can kill the app process, restrict background work, or impose receiver execution limits.

Design for:
- Process termination.
- Duplicate broadcasts.
- Multipart messages.
- Concurrent ingestion.
- Database lock/retry.
- Device reboot.
- App update.
- Permission revocation.
- Battery optimization and OEM background restrictions.
- Work scheduling constraints.

A durable native queue can protect messages until the application processes them. A Kotlin SQLite staging table is one option. Avoid maintaining two independent sources of truth indefinitely. Define a clear import protocol and idempotent handoff into Drift.

A minimal first release may stage messages and process them when the app is opened. If the product promises immediate alerts while the app is closed, that behavior must be implemented and tested explicitly using a supported background execution strategy.

## 8.5 MethodChannel contract

Define a versioned and documented platform contract. Example conceptual methods:

```text
getIngestionCapability()
getPendingMessages()
markMessageImported(nativeMessageId)
requestSupportedPermission()
getPlatformStatus()
```

Use stable identifiers and structured maps. Handle platform errors explicitly. Do not send unnecessary personal data across the bridge.

Flutter platform channel documentation: https://docs.flutter.dev/platform-integration/platform-channels

---

# 9. Parsing Engine Design

## 9.1 Parsing pipeline

```text
Raw message
   ↓
Fingerprint / deduplication check
   ↓
Normalization (without modifying stored original)
   ↓
Provider identification
   ↓
Category classification
   ↓
Message-type classification
   ↓
Provider-specific parser
   ↓
Field extraction
   ↓
Validation and consistency checks
   ↓
Typed parse result
   ↓
Database transaction
   ↓
Notification policy
   ↓
UI refresh
```

## 9.2 Parser contract

Initial domain types:

```dart
enum MessageProvider {
  cbe,
  telebirr,
  ethioTelecom,
  unknown,
}

enum MessageCategory {
  financial,
  telecom,
  security,
  promotional,
  general,
  unknown,
}

enum MessageType {
  moneyReceived,
  moneySent,
  accountDebit,
  payment,
  refund,
  packagePurchased,
  packageBalance,
  packageExpired,
  packageExhausted,
  lowBalance,
  securityAlert,
  unknown,
}

enum ParseStatus {
  parsed,
  partial,
  unrecognized,
}
```

Parser interface:

```dart
abstract interface class SmsParser {
  MessageProvider get provider;

  bool canParse(IncomingSms message);

  ParseResult parse(IncomingSms message);
}
```

The first implementation may use typed parse-result variants rather than a generic `Map<String, Object?>`. For example:
- `TransactionParseData`
- `PackageBalanceParseData`
- `PackagePurchaseParseData`
- `SecurityAlertParseData`

Typed results reduce invalid field combinations and improve maintainability.

## 9.3 Provider-specific parser responsibilities

### CBE
Initial templates:
- Incoming transfer.
- Outgoing transfer.
- Account debit.
- Other payment/debit formats discovered in the fixture set.

Do not classify every message containing “ETB” as a transaction. Use provider-specific message patterns and transaction semantics.

### Telebirr
Initial templates:
- Incoming transfer.
- Outgoing transfer.
- Merchant/payment transaction where supported.
- Transaction fee and VAT extraction.
- Reported wallet balance.
- Transaction reference.

A sample outgoing transfer pattern may contain:
- Transfer amount.
- Recipient name.
- Masked phone number.
- Date and time.
- Transaction reference.
- Service fee.
- VAT.
- Wallet balance.

The exact grammar must be validated against the redacted SMS fixture set. Do not assume every Telebirr message uses the same wording.

### Ethio Telecom
Initial templates:
- Package/resource balance.
- Package purchase.
- Package expiry.
- Resource exhaustion.
- Recharge or low-balance reminder.

A single balance message may contain several resources, each with its own quantity, unit, and expiry. Parse each resource as a separate observation. Do not assume all resources belong to one package instance.

## 9.4 Normalization rules

- Preserve the original raw SMS body.
- Create a normalized parsing copy.
- Normalize CRLF/LF and repeated whitespace.
- Handle commas in thousands separators.
- Keep decimal precision.
- Normalize known date/time formats only after identifying the source format.
- Preserve phone numbers as received, including masking.
- Preserve unknown tokens rather than deleting them.
- Do not translate or rewrite the original message.

## 9.5 Financial value handling

Use integer minor units rather than floating-point values.

Examples:
- ETB 600.00 → `60000` minor units.
- ETB 0.87 → `87` minor units.
- ETB 0.08 → `8` minor units.

Store the currency code separately. Confirm the decimal convention for each supported template.

Fields:
- `amountMinor`
- `feeMinor`
- `taxMinor`
- `otherChargesMinor`
- `totalDebitMinor`
- `balanceMinor`

Do not assume that `totalDebitMinor = amountMinor + feeMinor + taxMinor` unless the source semantics confirm it and the components are complete. If calculated, record that it is derived and retain the source components.

## 9.6 Telecom resource units

Represent quantity and unit separately.

Examples:
- 1,229 MB → amount `1229`, unit `MB`.
- 438 minutes → amount `438`, unit `MINUTE`.
- 120 SMS → amount `120`, unit `SMS`.

Do not convert MB to GB in stored source data unless the conversion convention is explicit. UI can display a friendly conversion while retaining the original amount/unit.

## 9.7 Validation rules

- Missing transaction amount: do not create a complete transaction.
- Missing counterparty: allow partial result if the transaction itself is clear.
- Invalid date: do not invent a date; retain the message timestamp separately.
- Unknown fee: store as null, not zero.
- Unknown balance: store as null.
- Missing expiry: do not infer one.
- Duplicate transaction reference within the same provider: flag as potential duplicate.
- Conflicting amounts or inconsistent totals: mark for review.
- Unrecognized message: retain original message and parse status.

## 9.8 Parser versioning and reprocessing

Every parser should expose a version. Store:
- Parser name.
- Parser version.
- Parse status.
- Parse timestamp.
- Validation warnings.

When parser logic improves, the app may reprocess historical messages. Reprocessing must be deterministic, auditable, and idempotent. Preserve the raw source message. Define whether corrected parsed records replace old derived records or are stored as revisions.

---

# 10. Data Model and Database Design

## 10.1 Entity relationship overview

```text
messages
  ├── transactions (0..1 or future 0..many)
  ├── package_balances (0..many)
  ├── alerts (0..many)
  └── parse_attempts (0..many)

package_instances
  └── package_balances (0..many)
```

A message may produce no structured record, one transaction, multiple resource observations, and/or one or more alerts depending on message type.

## 10.2 Core tables

### `messages`

| Field | Type | Notes |
|---|---|---|
| id | TEXT / UUID | Primary key |
| sender | TEXT nullable | Sender/origin address when available |
| body | TEXT | Original SMS body |
| received_at | INTEGER | UTC epoch milliseconds |
| provider | TEXT | Provider enum |
| category | TEXT | Category enum |
| message_type | TEXT | Classified type |
| processing_status | TEXT | pending / parsed / partial / unrecognized / failed |
| parser_version | TEXT nullable | Version used |
| fingerprint | TEXT | Unique deduplication fingerprint |
| created_at | INTEGER | Record creation time |

### `transactions`

| Field | Type | Notes |
|---|---|---|
| id | TEXT / UUID | Primary key |
| message_id | TEXT | Foreign key to messages |
| provider | TEXT | Provider |
| transaction_type | TEXT | received / sent / debit / payment / refund |
| amount_minor | INTEGER | Amount in minor currency units |
| currency | TEXT | e.g. ETB |
| fee_minor | INTEGER nullable | Null means unknown/not stated |
| tax_minor | INTEGER nullable | Null means unknown/not stated |
| other_charges_minor | INTEGER nullable | Null means unknown/not stated |
| total_debit_minor | INTEGER nullable | Explicit or validated derived total |
| counterparty_name | TEXT nullable | Sender/recipient/merchant |
| counterparty_phone | TEXT nullable | Preserve masking |
| reported_balance_minor | INTEGER nullable | Balance stated in SMS |
| transaction_at | INTEGER nullable | Provider transaction time |
| reference | TEXT nullable | Provider transaction reference |
| created_at | INTEGER | Creation time |

### `package_instances`

| Field | Type | Notes |
|---|---|---|
| id | TEXT / UUID | Primary key |
| provider | TEXT | Provider |
| package_name | TEXT nullable | Only if identified |
| activated_at | INTEGER nullable | Known activation time |
| expires_at | INTEGER nullable | Known expiry |
| status | TEXT | active / expired / exhausted / unknown |
| created_at | INTEGER | Creation time |

### `package_balances`

| Field | Type | Notes |
|---|---|---|
| id | TEXT / UUID | Primary key |
| package_instance_id | TEXT nullable | Nullable when association is uncertain |
| message_id | TEXT | Source message |
| resource_type | TEXT | data / voice / sms / night_data / other |
| remaining_amount | REAL or INTEGER | Choose safe numeric representation per unit |
| unit | TEXT | MB / GB / MINUTE / SMS |
| observed_at | INTEGER | Observation timestamp |
| expires_at | INTEGER nullable | Resource expiry if stated |
| created_at | INTEGER | Creation time |

For resource quantities, prefer integer quantities in the smallest meaningful source unit where possible. If fractional quantities are supported, define precision explicitly rather than relying on arbitrary floating point.

### `alerts`

| Field | Type | Notes |
|---|---|---|
| id | TEXT / UUID | Primary key |
| message_id | TEXT nullable | Source message |
| alert_type | TEXT | transaction / expiry / exhausted / security / low_balance |
| title | TEXT | Concise title |
| description | TEXT | Safe summary |
| priority | INTEGER | Defined priority scale |
| is_read | BOOLEAN | Read state |
| created_at | INTEGER | Creation time |

### `parse_attempts`

| Field | Type | Notes |
|---|---|---|
| id | TEXT / UUID | Primary key |
| message_id | TEXT | Source message |
| parser_name | TEXT | Parser identifier |
| parser_version | TEXT | Version |
| status | TEXT | parsed / partial / unrecognized / failed |
| warnings | TEXT nullable | Structured JSON or normalized text |
| attempted_at | INTEGER | Attempt timestamp |

## 10.3 Indexes and constraints

Recommended:
- Unique index on `messages.fingerprint`.
- Index on `messages.received_at`.
- Index on `messages.provider, messages.category`.
- Index on `transactions.transaction_at`.
- Index on `transactions.provider, transactions.reference` where reference is not null.
- Index on `transactions.transaction_type`.
- Index on `package_balances.resource_type, observed_at`.
- Index on `package_balances.expires_at`.
- Index on `alerts.is_read, alerts.created_at`.

Provider transaction references should not be globally unique unless the provider guarantees global uniqueness. Use provider-scoped uniqueness or duplicate detection logic.

## 10.4 Deduplication fingerprint

A candidate fingerprint can be generated from normalized sender, normalized body, and a time bucket or source message identifier when available. Do not rely only on body text because two legitimate messages can have identical wording. Where possible, use the platform's stable message identity and provider transaction reference as additional signals.

## 10.5 Database transaction boundary

Persist the original message and derived records atomically:
1. Insert or locate the message by fingerprint.
2. Insert parse attempt.
3. Insert transaction or package observations.
4. Insert alerts.
5. Update processing status.
6. Commit.

If any required write fails, roll back and retry safely.

---

# 11. Privacy, Security, and Data Governance

## 11.1 Data classification

SMS content can contain sensitive financial and personal information, including names, phone numbers, transaction references, and balances. Treat all raw messages and derived records as sensitive.

## 11.2 MVP privacy posture

- No user account.
- No cloud backend.
- No advertising SDK.
- No analytics SDK that collects SMS content.
- No transmission of raw SMS to external servers.
- Local SQLite storage.
- User-controlled deletion.
- Privacy policy accessible in-app and through Play Console.
- No use of SMS data for advertising or unrelated profiling.

If any third-party SDK is introduced, review its data collection and update the privacy policy and Data safety declarations accordingly.

## 11.3 Security controls

- Use Android app sandboxing.
- Consider encrypting sensitive local database content at rest; select a maintained library and document key management.
- Do not hard-code encryption keys in the application.
- Use Android Keystore-backed key material where an encryption design requires it.
- Avoid logging raw SMS, account balances, phone numbers, names, or references.
- Redact sensitive data in crash reports and diagnostics.
- Validate imported content as untrusted input.
- Use database migrations and safe error handling.
- Protect exported files and warn users before sharing them.
- Ensure notification previews respect privacy settings.
- Minimize permission scope.
- Keep dependencies updated and review their security posture.

## 11.4 Data retention and deletion

Provide controls to:
- Delete one message and its derived records.
- Delete all messages and derived records.
- Clear local app data.
- Optionally retain non-sensitive app settings after clearing history, if the user chooses.

If the product remains account-free, account deletion functionality is not applicable in the same way as an account-based service, but local data deletion must still be clear and usable. If accounts or cloud sync are added later, implement account deletion both in-app and through an external web resource as required by Google Play policy.

## 11.5 Privacy policy content checklist

The published privacy policy must explain:
- What data the app accesses.
- Why the app accesses it.
- Whether data remains on-device.
- Whether any data is transmitted or shared.
- Any third-party SDKs and their data practices.
- Security measures.
- Retention and deletion controls.
- Developer identity and privacy contact.
- How users can ask privacy questions.

Do not publish a template that says “we collect no data” if the app reads and stores SMS locally. The policy must accurately describe access and local processing even when no data is uploaded.

---

# 12. Google Play Store and Android Release Requirements

**Policy snapshot date:** 22 November 2026. Google Play policies and technical requirements change. Re-check the official pages immediately before submission.

## 12.1 Restricted SMS permissions

Google Play's SMS and Call Log permissions policy is the largest release risk for this product.

Current policy documentation states that SMS permissions are restricted and that apps generally must be actively registered as the default SMS or Assistant handler before requesting them. The permissions must be necessary for the app's approved core functionality, and declarations are subject to review.

Official sources:
- https://support.google.com/googleplay/android-developer/answer/10208820
- https://support.google.com/googleplay/android-developer/answer/16558241

**Release gate:** Do not submit an APK/AAB containing restricted SMS permissions until the selected use case, default-handler status (if applicable), permission declaration, prominent disclosure, and policy eligibility have been reviewed.

Do not assume that:
- A user's consent alone makes restricted SMS permissions acceptable.
- Sideloading automatically grants access or solves Android permission restrictions.
- Notification-listener access is an approved substitute for SMS permissions.
- A financial-message parser automatically qualifies for an exception.

## 12.2 Privacy policy

Google Play requires every app to provide a privacy policy link in Play Console and a privacy policy or link inside the app. The policy must accurately disclose data access, collection, use, sharing, security, retention, and deletion.

The policy must be publicly accessible, non-geofenced, and hosted at an active URL; Google Play's guidance says it should not be a PDF.

Source: https://support.google.com/googleplay/android-developer/answer/10144311

## 12.3 Data safety section

Complete the Data safety form accurately. Disclose the app's data practices, including relevant third-party SDK behavior. Ensure the Data safety form matches the privacy policy and actual runtime behavior.

Source: https://support.google.com/googleplay/android-developer/answer/10144311

Do not automatically select “no data collected” without assessing Google's definitions and the app's actual behavior. Local-only processing does not remove the obligation to disclose data access accurately.

## 12.4 Account deletion

If the app allows users to create an account, Google Play requires an in-app way to request account deletion and an external web resource for requesting deletion. Associated user data must be deleted in accordance with the policy.

The initial product is account-free, so avoid adding accounts unless they provide a real product benefit.

Source: https://support.google.com/googleplay/android-developer/answer/13327111

## 12.5 Target API level

As published by Android Developers, starting **31 August 2026**, new apps and app updates submitted to Google Play must target **Android 16 (API level 36) or higher**, with listed platform-specific exceptions. Verify the current requirement at submission time.

Source: https://developer.android.com/google/play/requirements/target-sdk

## 12.6 New personal developer account testing

For personal Play Console developer accounts created after 13 November 2023, Google Play currently requires a closed test with at least **12 testers opted in continuously for at least 14 days** before applying for production access. Production access also requires answering Play Console questions about the test and app readiness.

This requirement depends on account type and creation date. Confirm the account-specific requirement in Play Console.

Source: https://support.google.com/googleplay/android-developer/answer/14151465

## 12.7 Store listing preparation

Prepare:
- App name.
- Short description.
- Full description.
- App icon.
- Phone screenshots.
- Feature graphic if required by the current listing flow.
- App category.
- Contact email.
- Privacy policy URL.
- Data safety form.
- Content rating questionnaire.
- Target audience and age declarations.
- Ads declaration.
- App access instructions if reviewers need access to any restricted functionality.
- Permissions declaration and video/demo evidence if requested by Play Console.

Use truthful claims. Do not claim official integration, bank partnership, real-time account access, guaranteed transaction accuracy, or automatic SMS reading unless those statements are demonstrably true and permitted.

## 12.8 Permissions and disclosures

Request only permissions required by implemented functionality. Explain sensitive access in context before the system prompt. The disclosure must describe what data is accessed and why. Ensure the actual behavior matches the disclosure.

Possible Android permissions will depend on the final ingestion and notification design. Do not add all possible permissions at project initialization.

## 12.9 Release checklist

- [ ] Confirm SMS ingestion strategy and policy eligibility.
- [ ] Remove unused and restricted permissions.
- [ ] Verify target API requirement.
- [ ] Complete privacy policy.
- [ ] Complete Data safety form.
- [ ] Complete content rating and target audience declarations.
- [ ] Prepare accurate store listing and screenshots.
- [ ] Verify notification behavior and permission prompts.
- [ ] Test data deletion.
- [ ] Test on multiple Android versions and OEM devices.
- [ ] Run internal testing.
- [ ] Run closed testing if required for the developer account.
- [ ] Prepare reviewer instructions and demo flow.
- [ ] Upload signed Android App Bundle.
- [ ] Review pre-launch report and policy status.
- [ ] Roll out gradually and monitor crashes and feedback.

---

# 13. Testing and Quality Strategy

## 13.1 Testing layers

### Unit tests
- Normalization.
- Provider identification.
- Classification.
- Each provider parser.
- Numeric conversion.
- Date/time parsing.
- Validation rules.
- Fingerprint generation.
- Notification policy.

### Database tests
- Insert and query.
- Foreign keys.
- Unique constraints.
- Migrations.
- Atomic writes.
- Deletion cascades.
- Reprocessing behavior.

### Widget tests
- Dashboard values.
- Transaction list.
- Empty states.
- Partial parse labels.
- Unrecognized messages.
- Privacy preview settings.
- Dark theme and text scaling.

### Integration tests
- Manual import to parser to database to UI.
- Message deletion and derived-record deletion.
- Notification creation.
- Permission denial.
- App restart and recovery.
- Native staging queue handoff if implemented.

### Device tests
- Different Android versions.
- Different OEM devices.
- Dual SIM devices.
- Multipart SMS.
- App process killed.
- Reboot.
- Battery saver.
- Notification permission denied.
- Notification channels disabled.
- Locale and timezone differences.

## 13.2 Parser fixture strategy

Maintain redacted fixtures:

```text
test/fixtures/
├── cbe/
│   ├── incoming_transfer_001.txt
│   ├── outgoing_transfer_001.txt
│   └── account_debit_001.txt
├── telebirr/
│   ├── incoming_transfer_001.txt
│   ├── outgoing_transfer_001.txt
│   └── payment_001.txt
└── ethio_telecom/
    ├── balance_multiple_resources_001.txt
    ├── package_purchase_001.txt
    ├── package_expired_001.txt
    └── resource_exhausted_001.txt
```

Never commit real personal financial SMS to a public repository. Replace names, phone numbers, account identifiers, and transaction references with synthetic values while preserving message structure and formatting.

## 13.3 Parser test assertions

For each fixture, verify:
- Provider.
- Category.
- Message type.
- Parse status.
- Amount and currency.
- Fee and tax.
- Counterparty.
- Phone number masking.
- Transaction reference.
- Reported balance.
- Date and time.
- Resource type and quantity.
- Unit.
- Expiry timestamp.
- Number of extracted resource observations.
- Warnings and missing fields.

Also test:
- Missing fields.
- Unexpected whitespace.
- Commas and decimal separators.
- New wording.
- Truncated messages.
- Duplicate messages.
- Similar but unrelated messages.
- Invalid dates.
- Unknown provider.
- Multiple package resources with distinct expiry dates.

## 13.4 Quality targets

Suggested initial targets (validate with actual fixture coverage):
- 100% pass rate on approved parser fixtures.
- Zero duplicate transactions in deterministic duplicate tests.
- Zero fabricated values in missing-field tests.
- No crash on unknown SMS input.
- No raw SMS in production logs.
- Dashboard opens and displays local data offline.
- Database migration tests pass for every released schema version.

Do not market a parser accuracy percentage until it has been measured on a representative, consented, redacted dataset.

---

# 14. Performance, Reliability, and Observability

## 14.1 Performance

- Keep receiver work minimal.
- Avoid parsing large messages on the UI thread.
- Use database indexes for history queries.
- Paginate long histories.
- Avoid repeated full-table reads.
- Use Riverpod providers and Drift streams carefully to prevent unnecessary rebuilds.
- Keep parser regexes bounded and test them against long/malformed input.

## 14.2 Reliability

- Make ingestion idempotent.
- Persist before acknowledging completion where the platform allows.
- Retry recoverable failures.
- Keep unrecognized messages.
- Use schema migrations.
- Handle low storage and database errors.
- Provide a visible processing state when a message is pending.

## 14.3 Diagnostics

The MVP should prefer local diagnostics:
- Last successful processing time.
- Number of pending messages.
- Number of unrecognized messages.
- Parser version.
- Database version.

Do not collect raw SMS content in telemetry. If optional crash reporting is introduced, review the SDK and redact all sensitive fields.

---

# 15. Business Model and Commercial Strategy

## 15.1 Positioning

Position SMS Insight as a **private, local-first financial and telecom SMS organizer**, not as a bank, wallet, payment processor, accounting platform, or official provider application.

Possible value proposition:

> Understand your money and mobile packages at a glance. SMS Insight organizes supported bank, mobile-money, and telecom messages into clear transaction summaries and resource balances, with processing designed to stay on your device.

## 15.2 Initial target market

Start with Android users in Ethiopia who receive frequent SMS from:
- Banks.
- Mobile-money services.
- Telecom operators.

Potential early segments:
- Individuals with multiple financial services.
- Drivers and field workers.
- Small merchants.
- Freelancers and self-employed workers.
- People who frequently purchase data and voice bundles.

Validate demand through interviews and pilot testing before selecting a monetization model.

## 15.3 Monetization options

### Model A: Freemium (recommended to test first)

**Free**
- Core parsing for supported providers.
- Transaction history.
- Telecom balance overview.
- Basic alerts.
- Local-only storage.

**Premium**
- Advanced filters and summaries.
- Extended history tools.
- Custom alert rules.
- Multiple profile/workspace support if later justified.
- Export reports.
- Advanced package and spending insights.

Do not paywall basic privacy, deletion, or access to a user's own original messages.

### Model B: One-time purchase
A single payment unlocks premium features. This may be easier to understand than a subscription for a lightweight utility, but revenue is not recurring.

### Model C: Subscription
Potential only if the product provides continuing value such as secure backup, cross-device sync, family/workspace features, or advanced reporting. Cloud features would change the privacy and security architecture and require a new data governance review.

### Model D: Business edition
A future version could help small businesses organize transaction notifications and produce simple summaries. This requires careful separation between personal and business data and should not be marketed as audited accounting software.

## 15.4 Advertising

Advertising is not recommended for the initial product because:
- Financial SMS data is highly sensitive.
- Ads can undermine user trust.
- Ad SDKs may collect device or usage data.
- Google Play restricts using SMS data for advertising or unrelated purposes.

If ads are ever considered, they must not use SMS content or inferred financial information for targeting. Reassess policy and privacy disclosures before adding any ad SDK.

## 15.5 Pricing research

Do not set a final price based on assumptions. Test:
- Free-only adoption.
- One-time premium unlock.
- Monthly and annual subscription willingness.
- Business licensing interest.

Interview users and test willingness to pay using clear feature descriptions. Price in local purchasing-power context and account for Google Play billing rules, taxes, currency availability, and payment access in target markets.

## 15.6 Go-to-market plan

### Phase 1: Problem validation
- Interview 15–25 target users.
- Observe how they currently interpret financial and telecom SMS.
- Identify the most frequent message templates.
- Test whether manual import provides enough value.
- Validate trust and privacy concerns.

### Phase 2: Closed pilot
- Recruit users with varied devices and providers.
- Use redacted/synthetic fixtures for development.
- Ask pilot users to report unsupported templates without sharing unredacted financial data.
- Measure parsing success and user comprehension.

### Phase 3: Public launch
- Launch with a limited, accurate provider support list.
- Publish privacy policy and support channel.
- Provide a simple tutorial.
- Monitor reviews and unsupported-message reports.
- Expand parser coverage based on evidence.

### Phase 4: Expansion
- Add additional banks and mobile-money providers.
- Improve Amharic and Tigrinya localization.
- Consider export and premium insights.
- Reassess cloud sync only if users request it and a secure business case exists.

## 15.7 Key business metrics

- Weekly active users.
- Onboarding completion rate.
- Number of messages imported per active user.
- Supported-message parse success rate.
- Partial/unrecognized rate by provider and template.
- Duplicate record rate.
- Notification opt-in rate.
- 7-day and 30-day retention.
- User-reported trust and usefulness.
- Premium conversion rate, if monetization is introduced.
- Support requests per 1,000 active users.

Do not optimize for the volume of SMS collected. Optimize for user value, accuracy, retention, and trust.

## 15.8 Competitive differentiation

Potential differentiation:
- Ethiopian provider-specific message templates.
- Local-first processing.
- Clear separation of amount, fees, taxes, and total debit.
- Multiple telecom resources and expiry dates extracted from one message.
- Original-message traceability.
- Offline use.
- Transparent partial/unrecognized handling.

These are hypotheses to validate, not claims of market uniqueness until a competitor review is completed.

---

# 16. Roadmap and Delivery Plan

## Phase 0: Policy and product validation
- Confirm initial product name.
- Review Google Play SMS policy and ingestion options.
- Decide whether to pursue default SMS role, manual import, or another compliant approach.
- Interview target users.
- Define initial message fixture catalogue.

**Exit criteria:** a viable, policy-reviewed ingestion plan and validated MVP scope.

## Phase 1: Domain and parser foundation
- Create Flutter project.
- Add domain enums and entities.
- Implement parser interface and registry.
- Build normalization and validation utilities.
- Implement Telebirr parser.
- Add fixture-based tests.

**Exit criteria:** deterministic tests for first provider pass.

## Phase 2: Provider coverage
- Implement CBE parser.
- Implement Ethio Telecom parser.
- Add partial and unrecognized outcomes.
- Add parser versioning and reprocessing tests.

**Exit criteria:** all approved initial fixtures pass.

## Phase 3: Persistence
- Implement Drift schema.
- Add migrations and indexes.
- Add repositories and atomic persistence.
- Add deduplication.
- Add message archive and source linking.

**Exit criteria:** import-to-database flow works offline and is idempotent.

## Phase 4: Core UI
- Onboarding.
- Dashboard.
- Transactions.
- Transaction detail.
- Packages.
- Alerts.
- Messages archive.
- Settings and deletion.

**Exit criteria:** user can understand, inspect, search, and delete records.

## Phase 5: Notifications and Android integration
- Implement local notifications.
- Implement notification privacy controls.
- Implement the approved ingestion strategy.
- Add native staging/background handling only where required.
- Test app termination, reboot, permissions, and OEM behavior.

**Exit criteria:** documented ingestion and notification behavior works reliably on the supported device matrix.

## Phase 6: Release preparation
- Security review.
- Privacy policy.
- Data safety.
- Store listing.
- Internal and closed testing.
- Accessibility review.
- Crash and performance review.
- Play Console policy submission.

**Exit criteria:** all release gates passed.

## Phase 7: Post-launch
- Monitor support feedback.
- Add provider templates based on evidence.
- Improve localization.
- Test premium features only after product-market validation.

---

# 17. Risks and Mitigations

| Risk | Impact | Mitigation |
|---|---|---|
| Google Play rejects SMS permission use | Critical | Resolve ingestion strategy before building restricted-permission flow |
| Provider changes SMS wording | High | Versioned parsers, fixtures, partial results, parser updates |
| Incorrect financial extraction | Critical | Deterministic validation, original message traceability, no guessing |
| Duplicate SMS delivery | Medium | Stable IDs, fingerprints, provider references, idempotent writes |
| Android background restrictions | High | Durable queue, explicit background design, OEM testing |
| Users distrust access to financial SMS | High | Local-first design, clear disclosure, no ads, transparent deletion |
| SMS body truncated by notification source | High | Treat notification listener as limited; mark incomplete data |
| Package balances incorrectly grouped | High | Separate observations and package instances; avoid guessed association |
| Device-specific behavior | Medium | Test across OEMs and Android versions |
| Monetization reduces adoption | Medium | Validate free value first; test willingness to pay |
| Sensitive data leaked in logs/fixtures | Critical | Redaction, secure development practices, repository checks |

---

# 18. Open Decisions

These decisions must be resolved before the relevant implementation phase:

1. **SMS ingestion and Play distribution:** Will the app become a default SMS handler, launch initially with manual import, or pursue a separately validated alternative?
2. **App identity:** Is “SMS Insight” the final name?
3. **Supported Android versions:** What minimum Android version and device set will be supported?
4. **Languages:** English only for the first release, or English plus Amharic?
5. **Transaction scope:** Which exact CBE and Telebirr templates are included in the first release?
6. **Telecom scope:** Which Ethio Telecom resource types and package messages are supported?
7. **Notification timing:** Should notifications be generated only while the app is processing, or must background processing be guaranteed?
8. **Encryption:** Will the local database be encrypted in the MVP, and which maintained implementation will be used?
9. **Export:** Is CSV/PDF export in MVP or later?
10. **Monetization:** Free launch first, or freemium from the first public version?

---

# 19. Definition of Done

A feature is complete only when:
- Requirements and edge cases are documented.
- Domain logic is independent of UI and platform code.
- Unit tests cover success, partial, invalid, and duplicate cases.
- Database changes include migrations.
- UI handles loading, empty, error, and partial states.
- Sensitive data is not written to logs.
- Accessibility and text scaling are checked.
- Privacy disclosures match actual behavior.
- The feature has been tested on a physical Android device where platform behavior matters.
- Documentation is updated.

The MVP is ready for public release only when:
- The ingestion strategy is policy-reviewed.
- Supported parsers pass the approved fixture suite.
- No critical data-integrity or privacy defects remain.
- Deletion works.
- Privacy policy and Data safety declarations are accurate.
- Required testing tracks and Play Console declarations are complete.
- Store listing claims match the implemented product.

---

# 20. Suggested Store Listing Draft

## App name
SMS Insight *(working name; availability and trademark review required)*

## Short description
Turn supported bank, mobile-money, and telecom SMS messages into clear summaries.

## Full description
SMS Insight helps you understand supported financial and telecom messages more easily.

Instead of reading long SMS paragraphs, view organized summaries of:
- Money received and sent.
- Transaction amounts, fees, and taxes when provided.
- Reported account or wallet balances.
- Internet, voice, and SMS package resources.
- Package expiry and important alerts.

Designed around privacy and clarity:
- Local-first processing in the initial version.
- Original messages remain available for verification.
- Unknown or incomplete messages are not treated as confirmed transactions.
- No payment or money-transfer functionality.

Supported providers and features depend on the version of the app. SMS ingestion availability also depends on Android capabilities and the app's approved permission model.

Do not publish this listing until every statement accurately describes the released build.

---

# 21. Initial Support and Feedback Process

Provide an in-app way to report:
- Unsupported message format.
- Incorrectly parsed information.
- Duplicate records.
- Notification issues.
- Data deletion issues.

The report flow should not automatically attach raw SMS. Ask users to review and redact personal data before sharing a sample. If a user voluntarily submits a sample, explain what is being sent and how it will be used.

Recommended support information:
- Support email: **[Add a monitored support email before release]**
- Privacy contact: **[Add privacy contact before release]**
- Website/privacy URL: **[Publish a stable public URL before release]**

Do not ship with placeholders.

---

# 22. Official References

The following official sources should be rechecked before implementation and release. Policy pages can change.

1. **Google Play SMS and Call Log permissions policy**  
   https://support.google.com/googleplay/android-developer/answer/10208820

2. **Google Play permissions and APIs that access sensitive information**  
   https://support.google.com/googleplay/android-developer/answer/16558241

3. **Google Play User Data policy, Privacy Policy, and Data safety**  
   https://support.google.com/googleplay/android-developer/answer/10144311

4. **Google Play account deletion requirements**  
   https://support.google.com/googleplay/android-developer/answer/13327111

5. **Google Play testing requirements for new personal developer accounts**  
   https://support.google.com/googleplay/android-developer/answer/14151465

6. **Android target API level requirements**  
   https://developer.android.com/google/play/requirements/target-sdk

7. **Android SMS intent APIs**  
   https://developer.android.com/reference/android/provider/Telephony.Sms.Intents

8. **Flutter platform channels**  
   https://docs.flutter.dev/platform-integration/platform-channels

9. **Drift documentation**  
   https://drift.simonbinder.eu/

10. **Flutter documentation**  
    https://docs.flutter.dev/

---

# 23. Final Product Recommendation

The strongest path is to separate the product's value from the unresolved SMS permission question.

Build the deterministic parsing engine, local database, manual import flow, dashboard, transaction history, telecom resource views, and notification UX first. This validates the core product and creates a working application without making the whole project dependent on restricted SMS access.

At the same time, investigate the Play policy and Android ingestion options. Treat automatic SMS reception as a release gate. If the app cannot qualify for the required SMS permissions without becoming a default SMS handler, make an explicit product decision rather than trying to bypass the policy.

The product's long-term value should be its accurate Ethiopian provider-specific parsing, useful presentation, privacy, and reliability—not merely its ability to read an SMS broadcast.

**End of document.**
