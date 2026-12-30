import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trading_journal/features/cloud/application/cloud_controller.dart';
import 'package:trading_journal/features/cloud/services/secure_credentials_store.dart';
import 'package:trading_journal/app/app.dart';
import 'package:trading_journal/app/router.dart';
import 'package:trading_journal/core/utils/trade_math.dart';
import 'package:trading_journal/core/widgets/floating_nav_dock.dart';
import 'package:trading_journal/features/calendar/application/calendar_controller.dart';
import 'package:trading_journal/features/psychology/application/psychology_controller.dart';
import 'package:trading_journal/features/risk/application/risk_controller.dart';
import 'package:trading_journal/features/risk/domain/risk_models.dart';
import 'package:trading_journal/features/trades/application/tags_controller.dart';
import 'package:trading_journal/features/trades/application/trades_controller.dart';
import 'package:trading_journal/features/trades/domain/trade_models.dart';

class _OfflineStore extends SecureCredentialsStore {
  @override
  Future<({String url, String anonKey})?> readSupabaseConfig() async => null;
  @override
  Future<Map<String, String>> readBrokerCredentials(String providerId) async =>
      const {};
}

void main() {
  for (final width in [320, 390, 430]) {
    testWidgets('Journal shell, keypad and review routes at $width dp', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({
        'pipslate_setup_complete': true,
      });
      tester.view.physicalSize = Size(width.toDouble(), 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final date = DateTime.now();
      final accounts = [
        AccountModel(
          id: 'cfd',
          name: 'Gold',
          marketType: 'cfd',
          currency: 'USD',
          startingBalance: 5000,
          createdAt: date,
          updatedAt: date,
        ),
      ];
      final trades = [
        if (width != 430)
          TradeRecord(
            id: 'a',
            accountId: 'cfd',
            symbol: 'XAUUSD',
            market: TradeMarket.cfd,
            direction: TradeDirection.long,
            status: TradeStatus.closed,
            entryPrice: 100,
            exitPrice: 105,
            quantity: 5,
            entryAt: date,
            exitAt: date,
            createdAt: date,
            updatedAt: date,
          ),
      ];
      final scope = ProviderContainer(
        overrides: [
          secureCredentialsStoreProvider.overrideWithValue(_OfflineStore()),
          bootstrapProvider.overrideWith((ref) async => const []),
          accountsStreamProvider.overrideWith((ref) => Stream.value(accounts)),
          allAccountsIncludingArchivedProvider.overrideWith(
            (ref) => Stream.value(accounts),
          ),
          accountTransactionsStreamProvider.overrideWith(
            (ref) => Stream.value(const []),
          ),
          allTradesStreamProvider.overrideWith((ref) => Stream.value(trades)),
          tradesStreamProvider.overrideWith((ref) => Stream.value(trades)),
          reviewsStreamProvider.overrideWith((ref) => Stream.value(const [])),
          tagsStreamProvider.overrideWith((ref) => Stream.value(const [])),
          mistakesStreamProvider.overrideWith((ref) => Stream.value(const [])),
          checklistTemplatesStreamProvider.overrideWith(
            (ref) => Stream.value(const []),
          ),
          playbooksStreamProvider.overrideWith((ref) => Stream.value(const [])),
        ],
      );
      addTearDown(scope.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: scope,
          child: const TradingJournalApp(),
        ),
      );
      final router = scope.read(appRouterProvider);
      router.go('/home');
      await tester.pumpAndSettle();
      final errors = <String>[];
      final original = FlutterError.onError;
      FlutterError.onError = (details) {
        if (details.exceptionAsString().contains('A RenderFlex overflowed')) {
          errors.add(
            '${router.routeInformationProvider.value.uri} ${details.exceptionAsString()} ${details.toString().split("The overflowing").first}',
          );
        } else {
          original!(details);
        }
      };
      try {
        Future<void> click(Finder f) async {
          await tester.tap(f.first);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }

        expect(find.byType(FloatingNavDock), findsOneWidget);
        expect(find.byTooltip('Add Trade'), findsOneWidget);
        await click(find.byTooltip('Add Trade'));
        expect(find.byType(FloatingNavDock), findsNothing);
        await click(find.byTooltip('Price keypad'));
        for (final digit in ['2', '6', '4', '0', '.', '5']) {
          await click(find.text(digit));
        }
        expect(find.text('2640.5'), findsWidgets);
        await click(find.text('Done'));
        router.pop();
        await tester.pumpAndSettle();
        await click(
          find.descendant(
            of: find.byType(FloatingNavDock),
            matching: find.text('Journal'),
          ),
        );
        if (trades.isNotEmpty) {
          await click(find.text('Filters'));
          expect(find.text('Filters & Sort'), findsOneWidget);
          await click(find.text('Show 1 Trade'));
        }
        await click(find.text('Calendar'));
        expect(find.byIcon(Icons.menu_book_rounded), findsOneWidget);
        await click(
          find.descendant(
            of: find.byType(FloatingNavDock),
            matching: find.text('Insights'),
          ),
        );
        expect(find.byIcon(Icons.analytics_rounded), findsOneWidget);
        await click(find.text('Overview'));
        await click(find.byTooltip('Tools & settings'));
        await click(find.text('Appearance'));
        await click(find.text('AMOLED dark'));
        await click(find.text('AMOLED dark'));
        router.pop();
        await tester.pumpAndSettle();
        router.pop();
        await tester.pumpAndSettle();
        expect(find.byType(BackdropFilter), findsNothing);
        for (final path in [
          '/accounts',
          '/calculator',
          '/psychology',
          '/playbooks',
          '/tags',
          '/data-io',
          '/cloud',
          '/calendar/day/2026-12-28',
          '/calendar/week/2026-12-28',
          if (trades.isNotEmpty) ...['/trades/a', '/trades/a/edit'],
        ]) {
          router.go(path);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: path);
          if (path == '/cloud' || path == '/data-io' || path == '/playbooks') {
            final controller = DefaultTabController.of(
              tester.element(find.byType(TabBarView)),
            );
            for (var i = 1; i < controller.length; i++) {
              controller.animateTo(i);
              await tester.pumpAndSettle();
              expect(tester.takeException(), isNull, reason: '$path tab $i');
            }
          }
        }
        if (trades.isNotEmpty) {
          router.go('/trades/a');
          await tester.pumpAndSettle();
          await click(find.byTooltip('Edit Trade'));
          await tester.enterText(find.byType(TextFormField).first, 'EURUSD');
          await tester.pumpAndSettle();
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
          await click(find.text('Keep editing'));
          expect(find.text('EURUSD'), findsWidgets);
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
          await click(find.text('Discard'));
          expect(find.byTooltip('Edit Trade'), findsOneWidget);
        }
        await tester.pumpWidget(const SizedBox.shrink());
        router.dispose();
      } finally {
        FlutterError.onError = original;
      }
      expect(errors, isEmpty, reason: errors.join('\n'));
    });
  }
}
