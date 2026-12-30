import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/database/account_repository.dart';
import '../../trades/application/trades_controller.dart';
import '../domain/risk_models.dart';
import '../../trades/domain/trade_models.dart';

final accountRepositoryProvider = Provider<AccountRepository>((ref) {
  return DriftAccountRepository(ref.watch(appDatabaseProvider));
});

final accountsStreamProvider = StreamProvider<List<AccountModel>>((ref) async* {
  await ref.watch(bootstrapProvider.future);
  yield* ref.watch(accountRepositoryProvider).watchAccounts();
});

final allAccountsIncludingArchivedProvider = StreamProvider<List<AccountModel>>(
  (ref) async* {
    await ref.watch(bootstrapProvider.future);
    yield* ref
        .watch(accountRepositoryProvider)
        .watchAccounts(includeArchived: true);
  },
);

final accountTransactionsStreamProvider =
    StreamProvider<List<AccountTransactionModel>>((ref) async* {
      await ref.watch(bootstrapProvider.future);
      yield* ref.watch(accountRepositoryProvider).watchTransactions();
    });

final accountSummariesProvider = Provider<List<AccountBalanceSummary>>((ref) {
  final accounts =
      ref.watch(allAccountsIncludingArchivedProvider).value ??
      const <AccountModel>[];
  final transactions =
      ref.watch(accountTransactionsStreamProvider).value ??
      const <AccountTransactionModel>[];
  final trades = ref.watch(allTradesStreamProvider).value ?? const [];
  ref.watch(journalDayProvider);
  final byAccount = <String, List<TradeRecord>>{};
  final flows = <String, List<AccountTransactionModel>>{};
  for (final t in trades) {
    (byAccount[t.accountId] ??= []).add(t);
  }
  for (final t in transactions) {
    (flows[t.accountId] ??= []).add(t);
  }
  return accounts
      .map(
        (acc) => RiskEngine.computeAccountSummary(
          account: acc,
          transactions: flows[acc.id] ?? const [],
          trades: byAccount[acc.id] ?? const [],
        ),
      )
      .toList();
});

final activeAccountSummariesProvider = Provider<List<AccountBalanceSummary>>((
  ref,
) {
  return ref
      .watch(accountSummariesProvider)
      .where((s) => !s.account.isArchived)
      .toList();
});

final combinedPortfolioSummaryProvider = Provider<CombinedPortfolioSummary>((
  ref,
) {
  final active = ref.watch(activeAccountSummariesProvider);
  final currency = active.firstOrNull?.account.currency;
  return RiskEngine.computeCombinedEquity(
    active.where((s) => s.account.currency == currency).toList(),
  );
});

final dailyRiskStatusesProvider = Provider<List<DailyRiskStatus>>((ref) {
  final active = ref.watch(activeAccountSummariesProvider);
  return active.map((s) => RiskEngine.evaluateDailyRisk(summary: s)).toList();
});

final riskStatusForAccountProvider = Provider.family<DailyRiskStatus?, String>((
  ref,
  accountId,
) {
  final statuses = ref.watch(dailyRiskStatusesProvider);
  for (final s in statuses) {
    if (s.accountId == accountId) return s;
  }
  return null;
});

/// Returns the active account's risk status, or when "All Accounts" is selected,
/// the highest-severity account that is breached/warning (or `null` if all safe).
final activeAccountRiskStatusProvider = Provider<DailyRiskStatus?>((ref) {
  final activeId = ref.watch(activeAccountIdProvider);
  final statuses = ref.watch(dailyRiskStatusesProvider);
  if (statuses.isEmpty) return null;

  if (activeId != null) {
    for (final s in statuses) {
      if (s.accountId == activeId) return s;
    }
  }

  for (final s in statuses) {
    if (s.level == DailyRiskLevel.breached) return s;
  }
  for (final s in statuses) {
    if (s.level == DailyRiskLevel.warning) return s;
  }
  return null;
});

class LockOnBreachNotifier extends Notifier<bool> {
  static const _prefKey = 'risk_lock_on_breach_v1';
  bool _changed = false;

  @override
  bool build() {
    _load();
    return true;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!ref.mounted || _changed) return;
    final stored = prefs.getBool(_prefKey);
    if (stored != null) state = stored;
  }

  Future<void> setEnabled(bool value) async {
    _changed = true;
    state = value;
    final prefs = await SharedPreferences.getInstance();
    if (!ref.mounted || state != value) return;
    await prefs.setBool(_prefKey, value);
  }
}

final lockOnBreachProvider = NotifierProvider<LockOnBreachNotifier, bool>(
  LockOnBreachNotifier.new,
);

class AccountActions {
  AccountActions(this._repo);

  final AccountRepository _repo;

  Future<void> saveAccount(AccountModel account) => _repo.saveAccount(account);
  Future<void> setArchived(String id, bool archived) =>
      _repo.setArchived(id, archived);
  Future<void> deleteAccount(String id) => _repo.deleteAccount(id);

  Future<void> saveTransaction(AccountTransactionModel tx) =>
      _repo.saveTransaction(tx);
  Future<void> deleteTransaction(String id) => _repo.deleteTransaction(id);
}

final accountActionsProvider = Provider<AccountActions>((ref) {
  return AccountActions(ref.watch(accountRepositoryProvider));
});
