import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../../features/alerts/data/alert_repository.dart';
import '../../features/alerts/presentation/models/alert_view.dart';
import '../../features/ingestion/data/drift_message_store.dart';
import '../../features/ingestion/data/method_channel_sms_gateway.dart';
import '../../features/ingestion/domain/drain_staged_messages_use_case.dart';
import '../../features/ingestion/domain/ingest_message_use_case.dart';
import '../../features/ingestion/domain/sms_gateway.dart';
import '../../features/ingestion/domain/ussd_dialer.dart';
import '../../features/insights/data/insights_repository.dart';
import '../../features/insights/domain/monthly_insights.dart';
import '../../features/messages/data/message_repository.dart';
import '../../features/notifications/data/local_notification_service.dart';
import '../../features/advice/data/advice_repository.dart';
import '../../features/advice/domain/generate_month_start_alert_use_case.dart';
import '../../features/advice/domain/monthly_advice.dart';
import '../../features/budget/data/budget_repository.dart';
import '../../features/budget/domain/generate_budget_alerts_use_case.dart';
import '../../features/budget/domain/spending_pace.dart';
import '../../features/categories/data/category_repository.dart';
import '../../features/notifications/data/preferences_repository.dart';
import '../../features/notifications/domain/deliver_alerts_use_case.dart';
import '../../features/notifications/domain/generate_expiry_alerts_use_case.dart';
import '../../features/notifications/domain/notification_preferences.dart';
import '../../features/notifications/domain/notification_service.dart';
import '../../features/onboarding/data/user_profile_repository.dart';
import '../../features/onboarding/domain/user_profile.dart';
import '../../features/messages/presentation/models/message_view.dart';
import '../../features/packages/data/package_repository.dart';
import '../../features/settings/data/data_management_repository.dart';
import '../../features/settings/data/trusted_sender_repository.dart';
import '../../features/transactions/data/transaction_repository.dart';
import '../../features/dashboard/presentation/money_flow.dart';
import '../../features/transactions/presentation/models/transaction_view.dart';
import '../../features/parsing/domain/parser_result.dart';
import '../../features/security/data/app_lock_repository.dart';
import '../database/app_database.dart';

/// The database, opened once for the app's lifetime.
///
/// Overridden in tests with an in-memory executor, which is why everything
/// below depends on this provider rather than constructing a database.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

final transactionRepositoryProvider = Provider<TransactionRepository>(
  (ref) => TransactionRepository(ref.watch(appDatabaseProvider)),
);

final packageRepositoryProvider = Provider<PackageRepository>(
  (ref) => PackageRepository(ref.watch(appDatabaseProvider)),
);

final alertRepositoryProvider = Provider<AlertRepository>(
  (ref) => AlertRepository(ref.watch(appDatabaseProvider)),
);

final messageRepositoryProvider = Provider<MessageRepository>(
  (ref) => MessageRepository(ref.watch(appDatabaseProvider)),
);

final dataManagementRepositoryProvider = Provider<DataManagementRepository>(
  (ref) => DataManagementRepository(ref.watch(appDatabaseProvider)),
);

final appLockRepositoryProvider = Provider<AppLockRepository>(
  (ref) => AppLockRepository(ref.watch(appDatabaseProvider)),
);

final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => CategoryRepository(ref.watch(appDatabaseProvider)),
);

final budgetRepositoryProvider = Provider<BudgetRepository>(
  (ref) => BudgetRepository(ref.watch(appDatabaseProvider)),
);

/// What the user is trying to keep the month under, if anything.
final monthlyLimitProvider = StreamProvider<double?>(
  (ref) => ref.watch(budgetRepositoryProvider).watchLimit(),
);

/// How this month is going against it.
final spendingPaceProvider = StreamProvider<SpendingPace>(
  (ref) => ref.watch(budgetRepositoryProvider).watchPace(),
);

final generateBudgetAlertsProvider = Provider<GenerateBudgetAlertsUseCase>(
  (ref) => GenerateBudgetAlertsUseCase(
    budget: ref.watch(budgetRepositoryProvider),
    alerts: ref.watch(alertRepositoryProvider),
  ),
);

final adviceRepositoryProvider = Provider<AdviceRepository>(
  (ref) => AdviceRepository(
    insights: ref.watch(insightsRepositoryProvider),
    budget: ref.watch(budgetRepositoryProvider),
  ),
);

/// What the finished month looked like, said in a few sentences.
final monthlyAdviceProvider = StreamProvider<MonthlyAdvice>(
  (ref) => ref.watch(adviceRepositoryProvider).watch(),
);

final generateMonthStartAlertProvider =
    Provider<GenerateMonthStartAlertUseCase>(
  (ref) => GenerateMonthStartAlertUseCase(
    advice: ref.watch(adviceRepositoryProvider),
    alerts: ref.watch(alertRepositoryProvider),
  ),
);

/// Every category, in the order the user arranged them.
final categoriesProvider = StreamProvider<List<Category>>(
  (ref) => ref.watch(categoryRepositoryProvider).watchCategories(),
);

/// Whether a PIN is set.
final appLockEnabledProvider = StreamProvider<bool>(
  (ref) => ref.watch(appLockRepositoryProvider).watchEnabled(),
);

/// Whether money figures on the dashboard are covered.
///
/// Covered on every launch rather than remembered. The point of the cover is
/// that opening the app in a taxi or a queue does not put a balance on the
/// screen, and a setting that remembers "shown" from last week does not do
/// that. One tap reveals them for as long as the app stays open.
final amountsHiddenProvider = NotifierProvider<AmountsHidden, bool>(
  AmountsHidden.new,
);

class AmountsHidden extends Notifier<bool> {
  @override
  bool build() => true;

  void toggle() => state = !state;
}

final preferencesRepositoryProvider = Provider<PreferencesRepository>(
  (ref) => PreferencesRepository(ref.watch(appDatabaseProvider)),
);

/// Light, dark, or whatever the phone is set to.
final themeModeProvider = StreamProvider<ThemeMode>(
  (ref) => ref.watch(preferencesRepositoryProvider).watchThemeMode(),
);

/// Notification preferences, defaulted until the user changes them.
final preferencesProvider = StreamProvider<NotificationPreferences>(
  (ref) => ref.watch(preferencesRepositoryProvider).watch(),
);

/// Shows notifications. Overridden in tests with a recorder.
final notificationServiceProvider = Provider<NotificationService>(
  (ref) => LocalNotificationService(),
);

/// Raises alerts about packages running down or out.
final generateExpiryAlertsProvider = Provider<GenerateExpiryAlertsUseCase>(
  (ref) => GenerateExpiryAlertsUseCase(
    packages: ref.watch(packageRepositoryProvider),
    alerts: ref.watch(alertRepositoryProvider),
  ),
);

/// Announces alerts the user has not been told about yet.
final deliverAlertsProvider = Provider<DeliverAlertsUseCase>(
  (ref) => DeliverAlertsUseCase(
    alerts: ref.watch(alertRepositoryProvider),
    preferences: ref.watch(preferencesRepositoryProvider),
    notifications: ref.watch(notificationServiceProvider),
  ),
);

final userProfileRepositoryProvider = Provider<UserProfileRepository>(
  (ref) => UserProfileRepository(ref.watch(appDatabaseProvider)),
);

/// The person using the app, or null before onboarding.
///
/// Also the gate on onboarding: no profile means it has not been done.
final userProfileProvider = StreamProvider<UserProfile?>(
  (ref) => ref.watch(userProfileRepositoryProvider).watchProfile(),
);

final trustedSenderRepositoryProvider = Provider<TrustedSenderRepository>(
  (ref) => TrustedSenderRepository(ref.watch(appDatabaseProvider)),
);

/// Addresses the user has vouched for, and their provider.
final trustedSendersProvider = StreamProvider<List<TrustedSenderEntry>>(
  (ref) => ref.watch(trustedSenderRepositoryProvider).watchTrusted(),
);

/// Addresses that have written to this phone but match no rule.
final unknownSendersProvider = StreamProvider<List<UnknownSenderEntry>>(
  (ref) => ref.watch(trustedSenderRepositoryProvider).watchUnknownSenders(),
);

/// The one way a message becomes stored data.
final ingestMessageProvider = Provider<IngestMessageUseCase>(
  (ref) => IngestMessageUseCase(
    store: DriftMessageStore(ref.watch(appDatabaseProvider)),
    // Read on each message, so trusting an address takes effect immediately.
    trustedSenders: ref.watch(trustedSenderRepositoryProvider).lookup,
  ),
);

/// The platform receiver. Overridden in tests with a fake.
final smsGatewayProvider = Provider<SmsGateway>((ref) => MethodChannelSmsGateway());

/// Dials service codes such as *804#, whose reply arrives as an ordinary
/// message through the receiver above.
final ussdDialerProvider = Provider<UssdDialer>((ref) => MethodChannelSmsGateway());

/// The code that makes Ethio Telecom send a package balance.
const String packageBalanceCode = '*804#';

/// Moves staged messages into the database.
final drainStagedMessagesProvider = Provider<DrainStagedMessagesUseCase>(
  (ref) => DrainStagedMessagesUseCase(
    gateway: ref.watch(smsGatewayProvider),
    ingest: ref.watch(ingestMessageProvider),
  ),
);

/// Whether the device can hand us received messages right now.
///
/// Invalidated after a permission request and whenever the app resumes, since
/// the user can change the permission in system settings while away.
final ingestionCapabilityProvider = FutureProvider<IngestionCapability>(
  (ref) => ref.watch(smsGatewayProvider).capability(),
);

/// What the transactions list is currently asking for.
///
/// A value type because it keys the provider family: two identical queries
/// must share one stream rather than opening a second.
class TransactionQuery {
  const TransactionQuery({
    this.kind,
    this.search = '',
    this.provider,
    this.from,
    this.to,
    this.minAmount,
    this.maxAmount,
  });

  /// Null means every type.
  final TxKind? kind;
  final String search;

  /// Null means every provider.
  final ProviderType? provider;

  /// Inclusive bounds on when the transaction happened.
  final DateTime? from;
  final DateTime? to;

  /// Inclusive bounds on the amount, in whole currency units.
  final double? minAmount;
  final double? maxAmount;

  /// How many filters are narrowing the list, for the UI to show at a glance.
  int get activeCount => [
    kind,
    provider,
    from ?? to,
    minAmount ?? maxAmount,
  ].where((value) => value != null).length;

  bool get isUnfiltered => activeCount == 0 && search.trim().isEmpty;

  TransactionQuery copyWith({
    TxKind? kind,
    String? search,
    ProviderType? provider,
    DateTime? from,
    DateTime? to,
    double? minAmount,
    double? maxAmount,
    bool clearKind = false,
    bool clearProvider = false,
    bool clearDates = false,
    bool clearAmounts = false,
  }) {
    return TransactionQuery(
      kind: clearKind ? null : (kind ?? this.kind),
      search: search ?? this.search,
      provider: clearProvider ? null : (provider ?? this.provider),
      from: clearDates ? null : (from ?? this.from),
      to: clearDates ? null : (to ?? this.to),
      minAmount: clearAmounts ? null : (minAmount ?? this.minAmount),
      maxAmount: clearAmounts ? null : (maxAmount ?? this.maxAmount),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is TransactionQuery &&
      other.kind == kind &&
      other.search == search &&
      other.provider == provider &&
      other.from == from &&
      other.to == to &&
      other.minAmount == minAmount &&
      other.maxAmount == maxAmount;

  @override
  int get hashCode =>
      Object.hash(kind, search, provider, from, to, minAmount, maxAmount);
}

final transactionsProvider =
    StreamProvider.family<TransactionPage, TransactionQuery>((ref, query) {
      return ref.watch(transactionRepositoryProvider).watchTransactions(query);
    });

final insightsRepositoryProvider = Provider<InsightsRepository>(
  (ref) => InsightsRepository(ref.watch(appDatabaseProvider)),
);

/// A month's spending, keyed by the first of that month.
final monthlyInsightsProvider =
    StreamProvider.family<MonthlyInsights, DateTime>((ref, month) {
      return ref.watch(insightsRepositoryProvider).watchMonth(month);
    });

/// The handful of transactions the dashboard shows.
final recentTransactionsProvider = StreamProvider<List<TransactionView>>(
  (ref) => ref.watch(transactionRepositoryProvider).watchRecent(),
);

/// Money in and out over a window, totalled by the database.
final moneyFlowProvider = StreamProvider.family<MoneyFlow, FlowPeriod>((
  ref,
  period,
) {
  final now = DateTime.now();
  final since = switch (period) {
    FlowPeriod.today => DateTime(now.year, now.month, now.day),
    FlowPeriod.week => now.subtract(const Duration(days: 7)),
    FlowPeriod.month => now.subtract(const Duration(days: 30)),
  };
  return ref.watch(transactionRepositoryProvider).watchMoneyFlow(since);
});

/// Every account's latest reported balance.
final accountBalancesProvider = StreamProvider<List<AccountBalance>>(
  (ref) => ref.watch(transactionRepositoryProvider).watchAccountBalances(),
);

/// The newest balance any message reported. Null until one does.
final latestReportedBalanceProvider = StreamProvider<ReportedBalance?>(
  (ref) => ref.watch(transactionRepositoryProvider).watchLatestReportedBalance(),
);

final resourcesProvider = StreamProvider<ResourcePage>(
  (ref) => ref.watch(packageRepositoryProvider).watchResources(),
);

final alertsProvider = StreamProvider.family<List<AlertView>, bool>(
  (ref, unreadOnly) =>
      ref.watch(alertRepositoryProvider).watchAlerts(unreadOnly: unreadOnly),
);

final unreadAlertCountProvider = StreamProvider<int>(
  (ref) => ref.watch(alertRepositoryProvider).watchUnreadCount(),
);

/// Null shows everything; true only recognised; false only unrecognised.
final messagesProvider = StreamProvider.family<List<MessageView>, bool?>(
  (ref, recognizedOnly) =>
      ref.watch(messageRepositoryProvider).watchMessages(recognizedOnly: recognizedOnly),
);
