import 'package:drift/drift.dart';

import '../../features/risk/domain/risk_models.dart';
import 'app_database.dart';

abstract class AccountRepository {
  Stream<List<AccountModel>> watchAccounts({bool includeArchived = false});
  Future<void> saveAccount(AccountModel account);
  Future<void> setArchived(String accountId, bool archived);
  Future<void> deleteAccount(String accountId);

  Stream<List<AccountTransactionModel>> watchTransactions({String? accountId});
  Future<void> saveTransaction(AccountTransactionModel transaction);
  Future<void> deleteTransaction(String transactionId);
}

/// Offline-first Drift repository for Phase 6 multi-account management,
/// deposits/withdrawals ledger, and per-account daily risk limits.
class DriftAccountRepository implements AccountRepository {
  DriftAccountRepository(this._db);

  final AppDatabase _db;

  AccountModel _toModel(Account r) {
    return AccountModel(
      id: r.id,
      name: r.name,
      broker: r.broker,
      marketType: r.marketType,
      currency: r.currency,
      startingBalance: r.startingBalance,
      dailyLossLimit: r.dailyLossLimit,
      dailyLossLimitPct: r.dailyLossLimitPct,
      maxTradesPerDay: r.maxTradesPerDay,
      defaultRiskPct: r.defaultRiskPct,
      isArchived: r.isArchived,
      createdAt: r.createdAt,
      updatedAt: r.updatedAt,
    );
  }

  @override
  Stream<List<AccountModel>> watchAccounts({bool includeArchived = false}) {
    final query = _db.select(_db.accounts)
      ..where((a) {
        final active = a.deletedAt.isNull();
        return includeArchived ? active : (active & a.isArchived.equals(false));
      })
      ..orderBy([(a) => OrderingTerm.asc(a.createdAt)]);
    return query.watch().map((rows) => rows.map(_toModel).toList());
  }

  @override
  Future<void> saveAccount(AccountModel account) async {
    final trimmed = account.name.trim();
    if (trimmed.isEmpty) {
      throw StateError('Account name cannot be empty.');
    }
    final now = DateTime.now().toUtc();
    await _db
        .into(_db.accounts)
        .insertOnConflictUpdate(
          AccountsCompanion.insert(
            id: account.id,
            name: trimmed,
            broker: Value(
              account.broker == null || account.broker!.trim().isEmpty
                  ? null
                  : account.broker!.trim(),
            ),
            marketType: Value(account.marketType),
            currency: Value(account.currency.toUpperCase()),
            startingBalance: Value(account.startingBalance),
            dailyLossLimit: Value(account.dailyLossLimit),
            dailyLossLimitPct: Value(account.dailyLossLimitPct),
            maxTradesPerDay: Value(account.maxTradesPerDay),
            defaultRiskPct: Value(account.defaultRiskPct),
            isArchived: Value(account.isArchived),
            createdAt: account.createdAt.toUtc(),
            updatedAt: now,
            deletedAt: const Value(null),
          ),
        );
  }

  @override
  Future<void> setArchived(String accountId, bool archived) async {
    final now = DateTime.now().toUtc();
    await _db.transaction(() async {
      if (archived) {
        final activeRows = await (_db.select(
          _db.accounts,
        )..where((a) => a.deletedAt.isNull() & a.isArchived.equals(false))).get();
        if (activeRows.length <= 1 && activeRows.any((a) => a.id == accountId)) {
          throw StateError('Keep at least one active account.');
        }
      }
      await (_db.update(
        _db.accounts,
      )..where((a) => a.id.equals(accountId))).write(
        AccountsCompanion(isArchived: Value(archived), updatedAt: Value(now)),
      );
    });
  }

  @override
  Future<void> deleteAccount(String accountId) async {
    final now = DateTime.now().toUtc();
    await _db.transaction(() async {
      final activeRows = await (_db.select(
        _db.accounts,
      )..where((a) => a.deletedAt.isNull() & a.isArchived.equals(false))).get();
      if (activeRows.length <= 1 && activeRows.any((a) => a.id == accountId)) {
        throw StateError('Cannot delete your last active account.');
      }
      await (_db.update(
        _db.accounts,
      )..where((a) => a.id.equals(accountId))).write(
        AccountsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );
      await (_db.update(
        _db.trades,
      )..where((t) => t.accountId.equals(accountId) & t.deletedAt.isNull()))
          .write(
        TradesCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );
      await (_db.update(
        _db.accountTransactions,
      )..where((tx) => tx.accountId.equals(accountId) & tx.deletedAt.isNull()))
          .write(
        AccountTransactionsCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
        ),
      );
    });
  }

  @override
  Stream<List<AccountTransactionModel>> watchTransactions({String? accountId}) {
    final query = _db.select(_db.accountTransactions)
      ..where((tx) {
        final notDeleted = tx.deletedAt.isNull();
        return accountId == null
            ? notDeleted
            : (notDeleted & tx.accountId.equals(accountId));
      })
      ..orderBy([(tx) => OrderingTerm.desc(tx.occurredAt)]);
    return query.watch().map(
      (rows) => rows
          .map(
            (r) => AccountTransactionModel(
              id: r.id,
              accountId: r.accountId,
              type: AccountTransactionType.fromKey(r.type),
              amount: r.amount,
              note: r.note,
              occurredAt: r.occurredAt,
              createdAt: r.createdAt,
              updatedAt: r.updatedAt,
            ),
          )
          .toList(),
    );
  }

  @override
  Future<void> saveTransaction(AccountTransactionModel transaction) async {
    if (!transaction.amount.isFinite || transaction.amount <= 0) {
      throw StateError('Amount must be greater than 0.');
    }
    final now = DateTime.now().toUtc();
    await _db
        .into(_db.accountTransactions)
        .insertOnConflictUpdate(
          AccountTransactionsCompanion.insert(
            id: transaction.id,
            accountId: transaction.accountId,
            type: transaction.type.key,
            amount: transaction.amount,
            note: Value(
              transaction.note == null || transaction.note!.trim().isEmpty
                  ? null
                  : transaction.note!.trim(),
            ),
            occurredAt: transaction.occurredAt.toUtc(),
            createdAt: transaction.createdAt.toUtc(),
            updatedAt: now,
            deletedAt: const Value(null),
          ),
        );
  }

  @override
  Future<void> deleteTransaction(String transactionId) async {
    final now = DateTime.now().toUtc();
    await (_db.update(
      _db.accountTransactions,
    )..where((tx) => tx.id.equals(transactionId))).write(
      AccountTransactionsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
      ),
    );
  }
}
