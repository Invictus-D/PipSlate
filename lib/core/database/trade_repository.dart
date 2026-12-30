import 'package:drift/drift.dart';

import '../../features/psychology/domain/psychology_models.dart';
import '../../features/trades/domain/trade_models.dart';
import '../seed/demo_seed_data.dart';
import '../seed/private_journal.dart';
import '../seed/showcase_seed_data.dart';
import '../utils/trade_math.dart';
import 'app_database.dart';

/// Lightweight account model used across Phase 1 trade forms and dashboard switcher.
class AccountItem {
  const AccountItem({
    required this.id,
    required this.name,
    required this.marketType,
    this.broker,
    this.currency = 'INR',
    this.startingBalance = 0,
  });

  final String id;
  final String name;
  final String marketType;
  final String? broker;
  final String currency;
  final double startingBalance;
}

abstract class TradeRepository {
  Future<void> ensureSeeded({bool seedShowcaseTrades = false});
  Future<List<AccountItem>> loadAccounts();
  Stream<List<TradeRecord>> watchTrades({String? accountId});
  Future<void> saveTrade(TradeRecord trade);
  Future<void> saveAll(List<TradeRecord> trades);
  Future<void> softDeleteTrade(String tradeId);
  Future<void> restoreTrade(String tradeId);
  Stream<List<TagModel>> watchTags();
  Future<TagModel> saveTag(TagModel tag);
  Future<void> deleteTag(String tagId);
}

/// Offline-first Drift implementation matching `docs/SCHEMA.md`.
class DriftTradeRepository implements TradeRepository {
  DriftTradeRepository(this._db);

  final AppDatabase _db;

  static const _seededFlagKey = 'seeded_demo_v1';
  static const defaultFnoAccountId = 'acc-fno-main';
  static const defaultEquityAccountId = 'acc-equity-swing';
  static const defaultPaperAccountId = 'acc-paper';

  @override
  Future<void> ensureSeeded({bool seedShowcaseTrades = false}) async {
    final existing = await (_db.select(
      _db.settings,
    )..where((s) => s.key.equals(_seededFlagKey))).getSingleOrNull();
    if (existing != null) {
      await _upgradeLegacyAccounts();
      if (seedShowcaseTrades) {
        await _seedShowcaseIfEmpty();
      }
      return;
    }

    final now = DateTime.now().toUtc();

    await _db.transaction(() async {
      await _db.batch((batch) {
        if (!PrivateJournal.enabled) {
          batch.insertAllOnConflictUpdate(_db.accounts, [
            AccountsCompanion.insert(
              id: defaultFnoAccountId,
              name: 'CFD',
              currency: const Value('USD'),
              marketType: const Value('cfd'),
              createdAt: now,
              updatedAt: now,
            ),
            AccountsCompanion.insert(
              id: defaultEquityAccountId,
              name: 'Forex',
              currency: const Value('USD'),
              marketType: const Value('forex'),
              createdAt: now,
              updatedAt: now,
            ),
            AccountsCompanion.insert(
              id: defaultPaperAccountId,
              name: 'Crypto',
              currency: const Value('USD'),
              marketType: const Value('crypto'),
              createdAt: now,
              updatedAt: now,
            ),
          ]);
        }
        batch.insertAllOnConflictUpdate(_db.mistakes, [
          for (var i = 0; i < DemoSeedData.defaultMistakes.length; i++)
            MistakesCompanion.insert(
              id: 'mistake-default-$i',
              name: DemoSeedData.defaultMistakes[i],
              isDefault: const Value(true),
              createdAt: now,
              updatedAt: now,
            ),
        ]);
      });

      for (var i = 0; i < DemoSeedData.defaultTags.length; i++) {
        final (tagName, tagHex) = DemoSeedData.defaultTags[i];
        final tag = TagModel(
          id: 'tag-default-$i',
          name: tagName,
          colorHex: tagHex,
        );
        await _db
            .into(_db.tags)
            .insertOnConflictUpdate(
              TagsCompanion.insert(
                id: tag.id,
                name: tag.name,
                colorHex: Value(tag.colorHex),
                createdAt: now,
                updatedAt: now,
              ),
            );
      }

      const templateId = 'tpl-default-pretrade';
      await _db
          .into(_db.checklistTemplates)
          .insertOnConflictUpdate(
            ChecklistTemplatesCompanion.insert(
              id: templateId,
              name: 'Default Pre-Trade Checklist',
              isDefault: const Value(true),
              createdAt: now,
              updatedAt: now,
            ),
          );
      for (var i = 0; i < DemoSeedData.defaultChecklist.length; i++) {
        await _db
            .into(_db.checklistTemplateItems)
            .insertOnConflictUpdate(
              ChecklistTemplateItemsCompanion.insert(
                id: 'tpl-item-$i',
                templateId: templateId,
                label: DemoSeedData.defaultChecklist[i],
                sortOrder: Value(i),
              ),
            );
      }

      // Seed 2 starter Playbooks for Phase 5 strategy comparison.
      const pbOrbId = 'pb-orb-breakout';
      const pbPullbackId = 'pb-pullback';
      await _db.batch((batch) {
        batch.insertAllOnConflictUpdate(_db.playbooks, [
          PlaybooksCompanion.insert(
            id: pbOrbId,
            name: 'ORB Breakout',
            description: const Value(
              'Opening range breakout with volume confirmation.',
            ),
            entryRules: const Value(
              '• Wait for 15m range close\n• Volume > 1.5x average\n• Risk <= 1%',
            ),
            exitRules: const Value(
              '• Trail SL below swing low\n• Partial exit at 2R',
            ),
            idealConditions: const Value('Trending / High momentum open'),
            colorHex: const Value('#10B981'),
            createdAt: now,
            updatedAt: now,
          ),
          PlaybooksCompanion.insert(
            id: pbPullbackId,
            name: 'Pullback',
            description: const Value(
              'Trend continuation entry on retest of key support/EMA.',
            ),
            entryRules: const Value(
              '• Higher timeframe trend aligned\n• Bullish/bearish rejection candle',
            ),
            exitRules: const Value(
              '• Target prior swing high/low\n• Hard SL behind structure',
            ),
            idealConditions: const Value('Steady trending market'),
            colorHex: const Value('#3B82F6'),
            createdAt: now,
            updatedAt: now,
          ),
        ]);
      });

      await _db
          .into(_db.settings)
          .insertOnConflictUpdate(
            SettingsCompanion.insert(
              key: _seededFlagKey,
              value: 'true',
              updatedAt: now,
            ),
          );
    });

    if (seedShowcaseTrades) {
      await _seedShowcaseIfEmpty();
    }
  }

  /// Seeds 48 realistic showcase trades + 7 reviews once when the database
  /// has no user trades yet, leaving existing user journals untouched.
  Future<void> _seedShowcaseIfEmpty() async {
    final marker =
        await (_db.select(_db.settings)
              ..where((s) => s.key.equals(ShowcaseSeedData.markerKey)))
            .getSingleOrNull();
    if (marker != null) return;

    final now = DateTime.now().toUtc();
    final existingTrades = await (_db.select(
      _db.trades,
    )..where((t) => t.deletedAt.isNull())).get();
    final hasUserTrades = existingTrades.any((t) => !_isDemo(t));
    if (hasUserTrades) {
      await _db
          .into(_db.settings)
          .insertOnConflictUpdate(
            SettingsCompanion.insert(
              key: ShowcaseSeedData.markerKey,
              value: 'skipped',
              updatedAt: now,
            ),
          );
      return;
    }

    final accounts = await (_db.select(
      _db.accounts,
    )..where((a) => a.deletedAt.isNull() & a.isArchived.equals(false))).get();
    if (accounts.isEmpty) return;

    final accountByMarket = <TradeMarket, String>{};
    for (final market in TradeMarket.supported) {
      final matched = accounts
          .where((a) => a.marketType == market.key)
          .firstOrNull;
      accountByMarket[market] = matched?.id ?? accounts.first.id;
    }

    const demoBalances = <TradeMarket, double>{
      TradeMarket.cfd: 15000,
      TradeMarket.forex: 10000,
      TradeMarket.crypto: 8000,
    };
    for (final acc in accounts) {
      final market = TradeMarket.fromKey(acc.marketType);
      final target = demoBalances[market];
      if (acc.startingBalance == 0 && target != null) {
        await (_db.update(
          _db.accounts,
        )..where((a) => a.id.equals(acc.id))).write(
          AccountsCompanion(
            startingBalance: Value(target),
            updatedAt: Value(now),
          ),
        );
      }
    }

    final availablePlaybooks = (await (_db.select(
      _db.playbooks,
    )..where((p) => p.deletedAt.isNull())).get()).map((p) => p.id).toSet();
    final availableTags = (await (_db.select(
      _db.tags,
    )..where((t) => t.deletedAt.isNull())).get()).map((t) => t.id).toSet();
    final availableMistakes = (await (_db.select(
      _db.mistakes,
    )..where((m) => m.deletedAt.isNull())).get()).map((m) => m.id).toSet();

    final anchorLocal = DateTime.now();
    final trades = ShowcaseSeedData.buildTrades(
      anchorLocal: anchorLocal,
      accountByMarket: accountByMarket,
      availablePlaybooks: availablePlaybooks,
      availableTags: availableTags,
      availableMistakes: availableMistakes,
    );
    await saveAll(trades);

    final reviews = ShowcaseSeedData.buildReviews(anchorLocal);
    await _db.batch((batch) {
      batch.insertAllOnConflictUpdate(
        _db.dailyReviews,
        reviews.map(
          (r) => DailyReviewsCompanion.insert(
            id: r.id,
            accountId: Value(r.accountId),
            reviewType: Value(r.reviewType.key),
            reviewDate: r.reviewDate,
            marketCondition: Value(r.marketCondition),
            wentWell: Value(r.wentWell),
            mistakesSummary: Value(r.mistakesSummary),
            lessons: Value(r.lessons),
            nextFocus: Value(r.nextFocus),
            mood: Value(r.mood),
            disciplineScore: Value(r.disciplineScore),
            createdAt: r.createdAt.toUtc(),
            updatedAt: now,
            deletedAt: const Value(null),
          ),
        ),
      );
    });

    await _db
        .into(_db.settings)
        .insertOnConflictUpdate(
          SettingsCompanion.insert(
            key: ShowcaseSeedData.markerKey,
            value: 'true',
            updatedAt: now,
          ),
        );
  }

  // Leave renamed or funded accounts and user trades untouched. Archive only
  // the original demo shells on an upgrade, keeping them recoverable.
  Future<void> _upgradeLegacyAccounts() async {
    const marker = 'market_accounts_v2';
    if (await (_db.select(
          _db.settings,
        )..where((s) => s.key.equals(marker))).getSingleOrNull() !=
        null) {
      return;
    }
    final accounts = await _db.select(_db.accounts).get();
    final now = DateTime.now().toUtc();
    const legacy = {
      defaultFnoAccountId: ('F&O Main', 'fno', 300000),
      defaultEquityAccountId: ('Equity Swing', 'equity', 500000),
      defaultPaperAccountId: ('Paper Trading', 'mixed', 100000),
    };
    await _db.transaction(() async {
      if (accounts.any((a) => legacy[a.id]?.$2 == a.marketType)) {
        for (final a in accounts) {
          final sample = legacy[a.id];
          if (sample == null ||
              sample.$1 != a.name ||
              sample.$2 != a.marketType ||
              sample.$3 != a.startingBalance ||
              a.createdAt != a.updatedAt ||
              a.isArchived ||
              a.deletedAt != null) {
            continue;
          }
          final tx =
              await (_db.select(_db.accountTransactions)
                    ..where((t) => t.accountId.equals(a.id))
                    ..limit(1))
                  .getSingleOrNull();
          if (tx != null) continue;
          final linked = await (_db.select(
            _db.trades,
          )..where((t) => t.accountId.equals(a.id))).get();
          if (linked.any((t) => !_isDemo(t))) continue;
          await (_db.update(
            _db.accounts,
          )..where((r) => r.id.equals(a.id))).write(
            AccountsCompanion(
              isArchived: const Value(true),
              updatedAt: Value(now),
            ),
          );
        }
        for (final market in TradeMarket.supported) {
          if (accounts.any(
            (a) =>
                a.marketType == market.key || a.id == 'journal-${market.key}',
          )) {
            continue;
          }
          await _db
              .into(_db.accounts)
              .insert(
                AccountsCompanion.insert(
                  id: 'journal-${market.key}',
                  name: market.label,
                  currency: const Value('USD'),
                  marketType: Value(market.key),
                  createdAt: now,
                  updatedAt: now,
                ),
              );
        }
      }
      await _db
          .into(_db.settings)
          .insertOnConflictUpdate(
            SettingsCompanion.insert(key: marker, value: '1', updatedAt: now),
          );
    });
  }

  bool _isDemo(Trade t) =>
      t.rationale?.startsWith('Demo ') == true &&
      DemoSeedData.trades.any(
        (d) =>
            d.id == t.id &&
            d.symbol == t.symbol &&
            d.entryPrice == t.entryPrice &&
            d.exitPrice == t.exitPrice &&
            d.quantity == t.quantity,
      );

  @override
  Future<List<AccountItem>> loadAccounts() async {
    final rows =
        await (_db.select(_db.accounts)
              ..where((a) => a.deletedAt.isNull() & a.isArchived.equals(false))
              ..orderBy([(a) => OrderingTerm.asc(a.createdAt)]))
            .get();
    return rows
        .map(
          (r) => AccountItem(
            id: r.id,
            name: r.name,
            marketType: r.marketType,
            broker: r.broker,
            currency: r.currency,
            startingBalance: r.startingBalance,
          ),
        )
        .toList();
  }

  @override
  Stream<List<TradeRecord>> watchTrades({String? accountId}) {
    const pageSize = 500;
    var cache = <String, (int, TradeRecord?)>{};
    // Observe writes even when the first page or the total count is unchanged.
    // Each query below reads the same SQLite snapshot, including child tables.
    return _db
        .customSelect('SELECT 1 AS journal_changed', readsFrom: {_db.trades})
        .watch()
        .asyncMap((_) async {
          final next = <String, (int, TradeRecord?)>{};
          final result = <TradeRecord>[];
          final cold = cache.isEmpty;
          await _db.transaction(() async {
            Map<String, TagModel>? tags;
            Map<String, Mistake>? mistakes;
            int? before;
            int afterRow = 0;
            while (true) {
              // The existing descending date indexes use ascending rowid for ties.
              // Keep that tie order for partial fills and same-second imports.
              final fields = cold ? '*' : 'id, revision, entry_at';
              final scope = accountId == null ? '' : 'AND account_id = ? ';
              final cursor = before == null
                  ? ''
                  : 'AND entry_at <= ? AND (entry_at < ? OR rowid > ?) ';
              final page = await _db
                  .customSelect(
                    'SELECT $fields, rowid AS cursor_id FROM trades '
                    'WHERE deleted_at IS NULL $scope$cursor'
                    'ORDER BY entry_at DESC, rowid ASC LIMIT $pageSize',
                    variables: [
                      if (accountId != null) Variable.withString(accountId),
                      if (before != null) ...[
                        Variable.withInt(before),
                        Variable.withInt(before),
                        Variable.withInt(afterRow),
                      ],
                    ],
                  )
                  .get();
              if (page.isEmpty) break;
              final changed = <String>[];
              for (final key in page) {
                final id = key.read<String>('id');
                final version = key.read<int>('revision');
                final old = cache[id];
                if (old != null && old.$1 == version) {
                  next[id] = old;
                } else {
                  next[id] = (version, null);
                  changed.add(id);
                }
              }
              if (changed.isNotEmpty) {
                tags ??= {
                  for (final t in await (_db.select(
                    _db.tags,
                  )..where((t) => t.deletedAt.isNull())).get())
                    t.id: TagModel(
                      id: t.id,
                      name: t.name,
                      colorHex: t.colorHex ?? '#3B82F6',
                    ),
                };
                mistakes ??= {
                  for (final m in await (_db.select(
                    _db.mistakes,
                  )..where((m) => m.deletedAt.isNull())).get())
                    m.id: m,
                };
                final rows = cold
                    ? page.map((row) => _db.trades.map(row.data)).toList()
                    : await (_db.select(
                        _db.trades,
                      )..where((t) => t.id.isIn(changed))).get();
                for (final trade in await _hydrate(rows, tags, mistakes)) {
                  next[trade.id] = (next[trade.id]!.$1, trade);
                }
              }
              if (page.length < pageSize) break;
              before = page.last.read<int>('entry_at');
              afterRow = page.last.read<int>('cursor_id');
            }
          });
          cache = next;
          for (final entry in next.values) {
            final trade = entry.$2;
            if (trade != null) result.add(trade);
          }
          return List<TradeRecord>.unmodifiable(result);
        })
        .distinct((a, b) {
          if (a.length != b.length) return false;
          for (var i = 0; i < a.length; i++) {
            if (!identical(a[i], b[i])) return false;
          }
          return true;
        });
  }

  Future<List<TradeRecord>> _hydrate(
    List<Trade> rows,
    Map<String, TagModel> tagById,
    Map<String, Mistake> mistakeById,
  ) async {
    final ids = rows.map((r) => r.id).toList();
    final execRows =
        await (_db.select(_db.tradeExecutions)
              ..where((e) => e.tradeId.isIn(ids) & e.deletedAt.isNull())
              ..orderBy([(e) => OrderingTerm.asc(e.executedAt)]))
            .get();
    final attachRows =
        await (_db.select(_db.attachments)
              ..where((a) => a.tradeId.isIn(ids) & a.deletedAt.isNull())
              ..orderBy([(a) => OrderingTerm.asc(a.createdAt)]))
            .get();
    final tagLinkRows = await (_db.select(
      _db.tradeTags,
    )..where((tt) => tt.tradeId.isIn(ids))).get();
    final tagsByTrade = <String, List<TagModel>>{};
    for (final link in tagLinkRows) {
      final tag = tagById[link.tagId];
      if (tag != null) {
        tagsByTrade.putIfAbsent(link.tradeId, () => []).add(tag);
      }
    }

    final mistakeLinkRows = await (_db.select(
      _db.tradeMistakes,
    )..where((tm) => tm.tradeId.isIn(ids))).get();
    final mistakesByTrade = <String, List<TradeMistakeLink>>{};
    for (final link in mistakeLinkRows) {
      final m = mistakeById[link.mistakeId];
      if (m != null) {
        mistakesByTrade
            .putIfAbsent(link.tradeId, () => [])
            .add(
              TradeMistakeLink(
                mistakeId: m.id,
                name: m.name,
                colorHex: m.colorHex ?? '#EF4444',
                estimatedCost: link.estimatedCost,
              ),
            );
      }
    }

    final checklistRows =
        await (_db.select(_db.tradeChecklistItems)
              ..where((ci) => ci.tradeId.isIn(ids))
              ..orderBy([(ci) => OrderingTerm.asc(ci.sortOrder)]))
            .get();
    final checklistByTrade = <String, List<TradeChecklistItemModel>>{};
    for (final ci in checklistRows) {
      checklistByTrade
          .putIfAbsent(ci.tradeId, () => [])
          .add(
            TradeChecklistItemModel(
              id: ci.id,
              tradeId: ci.tradeId,
              label: ci.label,
              isChecked: ci.isChecked,
              sortOrder: ci.sortOrder,
            ),
          );
    }

    final execByTrade = <String, List<TradeExecutionModel>>{};
    for (final e in execRows) {
      execByTrade
          .putIfAbsent(e.tradeId, () => [])
          .add(
            TradeExecutionModel(
              id: e.id,
              tradeId: e.tradeId,
              legType: ExecutionLegType.fromKey(e.legType),
              price: e.price,
              quantity: e.quantity,
              charges: e.charges,
              executedAt: e.executedAt,
              note: e.note,
            ),
          );
    }

    final attachByTrade = <String, List<TradeAttachmentModel>>{};
    for (final a in attachRows) {
      attachByTrade
          .putIfAbsent(a.tradeId, () => [])
          .add(
            TradeAttachmentModel(
              id: a.id,
              tradeId: a.tradeId,
              kind: AttachmentKind.fromKey(a.kind),
              filePath: a.filePath,
              caption: a.caption,
              createdAt: a.createdAt,
            ),
          );
    }

    return rows
        .where((r) => !_isDemo(r))
        .map(
          (r) => TradeRecord(
            id: r.id,
            accountId: r.accountId,
            symbol: r.symbol,
            market: TradeMarket.fromKey(r.market),
            direction: r.direction == 'short'
                ? TradeDirection.short
                : TradeDirection.long,
            status: TradeStatus.fromKey(r.status),
            entryPrice: r.entryPrice,
            exitPrice: r.exitPrice,
            quantity: r.quantity,
            lotSize: r.lotSize,
            quoteRate: r.quoteRate,
            stopLoss: r.stopLoss,
            takeProfit: r.takeProfit,
            entryAt: r.entryAt,
            exitAt: r.exitAt,
            brokerage: r.brokerage,
            stt: r.stt,
            gst: r.gst,
            otherCharges: r.otherCharges,
            slippage: r.slippage,
            rationale: r.rationale,
            notes: r.notes,
            setup: r.sector,
            executions: execByTrade[r.id] ?? const [],
            attachments: attachByTrade[r.id] ?? const [],
            tags: tagsByTrade[r.id] ?? const [],
            playbookId: r.playbookId,
            preMood: r.preMood,
            postMood: r.postMood,
            disciplineScore: r.disciplineScore,
            mistakes: mistakesByTrade[r.id] ?? const [],
            checklistItems: checklistByTrade[r.id] ?? const [],
            createdAt: r.createdAt,
            updatedAt: r.updatedAt,
          ),
        )
        .toList();
  }

  @override
  Future<void> saveTrade(TradeRecord trade) => saveAll([trade]);

  @override
  Future<void> saveAll(List<TradeRecord> trades) => _db.transaction(() async {
    final now = DateTime.now().toUtc();
    for (final trade in trades) {
      await _db
          .into(_db.trades)
          .insertOnConflictUpdate(
            TradesCompanion.insert(
              id: trade.id,
              accountId: trade.accountId,
              symbol: trade.symbol.trim().toUpperCase(),
              market: trade.market.key,
              sector: Value(trade.setup),
              direction: trade.direction == TradeDirection.short
                  ? 'short'
                  : 'long',
              status: Value(trade.status.key),
              entryPrice: trade.avgEntryPrice,
              exitPrice: Value(trade.avgExitPrice),
              quantity: trade.totalEntryQty,
              lotSize: Value(trade.lotSize),
              quoteRate: Value(trade.quoteRate),
              stopLoss: Value(trade.stopLoss),
              takeProfit: Value(trade.takeProfit),
              entryAt: trade.entryAt.toUtc(),
              exitAt: Value(trade.exitAt?.toUtc()),
              brokerage: Value(trade.brokerage),
              stt: Value(trade.stt),
              gst: Value(trade.gst),
              otherCharges: Value(trade.otherCharges),
              slippage: Value(trade.slippage),
              grossPnl: Value(trade.grossPnl),
              netPnl: Value(trade.netPnl),
              rMultiple: Value(trade.rMultiple),
              rationale: Value(trade.rationale),
              notes: Value(trade.notes),
              playbookId: Value(trade.playbookId),
              preMood: Value(trade.preMood),
              postMood: Value(trade.postMood),
              disciplineScore: Value(trade.disciplineScore),
              createdAt: trade.createdAt.toUtc(),
              updatedAt: now,
              deletedAt: const Value(null),
            ),
          );

      // Replace execution legs cleanly inside the transaction.
      await (_db.delete(
        _db.tradeExecutions,
      )..where((e) => e.tradeId.equals(trade.id))).go();
      if (trade.executions.isNotEmpty) {
        await _db.batch((batch) {
          batch.insertAll(
            _db.tradeExecutions,
            trade.executions.map(
              (leg) => TradeExecutionsCompanion.insert(
                id: leg.id,
                tradeId: trade.id,
                legType: leg.legType.key,
                price: leg.price,
                quantity: leg.quantity,
                charges: Value(leg.charges),
                executedAt: leg.executedAt.toUtc(),
                note: Value(leg.note),
                createdAt: now,
                updatedAt: now,
              ),
            ),
          );
        });
      }

      // Replace screenshot attachments cleanly inside the transaction.
      await (_db.delete(
        _db.attachments,
      )..where((a) => a.tradeId.equals(trade.id))).go();
      if (trade.attachments.isNotEmpty) {
        await _db.batch((batch) {
          batch.insertAll(
            _db.attachments,
            trade.attachments.map(
              (att) => AttachmentsCompanion.insert(
                id: att.id,
                tradeId: trade.id,
                kind: Value(att.kind.key),
                filePath: att.filePath,
                caption: Value(att.caption),
                createdAt: att.createdAt.toUtc(),
                updatedAt: now,
              ),
            ),
          );
        });
      }

      // Replace trade_tags links cleanly inside the transaction.
      await (_db.delete(
        _db.tradeTags,
      )..where((tt) => tt.tradeId.equals(trade.id))).go();
      if (trade.tags.isNotEmpty) {
        await _db.batch((batch) {
          batch.insertAll(
            _db.tradeTags,
            trade.tags.map(
              (tag) =>
                  TradeTagsCompanion.insert(tradeId: trade.id, tagId: tag.id),
            ),
          );
        });
      }

      // Replace trade_mistakes links cleanly inside the transaction.
      await (_db.delete(
        _db.tradeMistakes,
      )..where((tm) => tm.tradeId.equals(trade.id))).go();
      if (trade.mistakes.isNotEmpty) {
        await _db.batch((batch) {
          batch.insertAll(
            _db.tradeMistakes,
            trade.mistakes.map(
              (m) => TradeMistakesCompanion.insert(
                tradeId: trade.id,
                mistakeId: m.mistakeId,
                estimatedCost: Value(m.estimatedCost),
              ),
            ),
          );
        });
      }

      // Replace trade_checklist_items cleanly inside the transaction.
      await (_db.delete(
        _db.tradeChecklistItems,
      )..where((ci) => ci.tradeId.equals(trade.id))).go();
      if (trade.checklistItems.isNotEmpty) {
        await _db.batch((batch) {
          batch.insertAll(
            _db.tradeChecklistItems,
            trade.checklistItems.map(
              (ci) => TradeChecklistItemsCompanion.insert(
                id: ci.id,
                tradeId: trade.id,
                label: ci.label,
                isChecked: Value(ci.isChecked),
                sortOrder: Value(ci.sortOrder),
              ),
            ),
          );
        });
      }
    }
  });

  @override
  Future<void> softDeleteTrade(String tradeId) async {
    final now = DateTime.now().toUtc();
    await (_db.update(_db.trades)..where((t) => t.id.equals(tradeId))).write(
      TradesCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }

  @override
  Future<void> restoreTrade(String tradeId) async {
    final now = DateTime.now().toUtc();
    await (_db.update(_db.trades)..where((t) => t.id.equals(tradeId))).write(
      TradesCompanion(deletedAt: const Value(null), updatedAt: Value(now)),
    );
  }

  @override
  Stream<List<TagModel>> watchTags() {
    final query = _db.select(_db.tags)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    return query.watch().map(
      (rows) => rows
          .map(
            (r) => TagModel(
              id: r.id,
              name: r.name,
              colorHex: r.colorHex ?? '#3B82F6',
            ),
          )
          .toList(),
    );
  }

  @override
  Future<TagModel> saveTag(TagModel tag) async {
    final now = DateTime.now().toUtc();
    final trimmedName = tag.name.trim();
    if (trimmedName.isEmpty) {
      throw StateError('Tag name cannot be empty.');
    }

    return _db.transaction(() async {
      final allTags = await _db.select(_db.tags).get();
      Tag? nameConflict;
      for (final row in allTags) {
        if (row.name.toLowerCase() == trimmedName.toLowerCase() &&
            row.id != tag.id) {
          nameConflict = row;
          break;
        }
      }

      if (nameConflict != null) {
        if (nameConflict.deletedAt == null) {
          throw StateError('A tag named "$trimmedName" already exists.');
        }
        // Reactivate the previously soft-deleted tag instead of hitting UNIQUE(name).
        await (_db.update(
          _db.tags,
        )..where((t) => t.id.equals(nameConflict!.id))).write(
          TagsCompanion(
            name: Value(trimmedName),
            colorHex: Value(tag.colorHex),
            updatedAt: Value(now),
            deletedAt: const Value(null),
          ),
        );
        return TagModel(
          id: nameConflict.id,
          name: trimmedName,
          colorHex: tag.colorHex,
        );
      }

      await _db
          .into(_db.tags)
          .insertOnConflictUpdate(
            TagsCompanion.insert(
              id: tag.id,
              name: trimmedName,
              colorHex: Value(tag.colorHex),
              createdAt: now,
              updatedAt: now,
              deletedAt: const Value(null),
            ),
          );
      // Touch linked trades so active trade streams refresh renamed/recolored tags.
      final links = await (_db.select(
        _db.tradeTags,
      )..where((tt) => tt.tagId.equals(tag.id))).get();
      if (links.isNotEmpty) {
        final tradeIds = links.map((l) => l.tradeId).toList();
        await (_db.update(_db.trades)..where((t) => t.id.isIn(tradeIds))).write(
          TradesCompanion(updatedAt: Value(now)),
        );
      }
      return TagModel(id: tag.id, name: trimmedName, colorHex: tag.colorHex);
    });
  }

  @override
  Future<void> deleteTag(String tagId) async {
    final now = DateTime.now().toUtc();
    await _db.transaction(() async {
      final links = await (_db.select(
        _db.tradeTags,
      )..where((tt) => tt.tagId.equals(tagId))).get();
      await (_db.delete(
        _db.tradeTags,
      )..where((tt) => tt.tagId.equals(tagId))).go();
      await (_db.update(_db.tags)..where((t) => t.id.equals(tagId))).write(
        TagsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );

      if (links.isNotEmpty) {
        final tradeIds = links.map((l) => l.tradeId).toList();
        await (_db.update(_db.trades)..where((t) => t.id.isIn(tradeIds))).write(
          TradesCompanion(updatedAt: Value(now)),
        );
      }
    });
  }
}
