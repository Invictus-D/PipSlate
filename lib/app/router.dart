import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/widgets/floating_nav_dock.dart';
import '../features/settings/theme_controller.dart';
import '../features/analytics/analytics_screen.dart';
import '../features/calendar/calendar_screen.dart';
import '../features/calendar/daily_review_screen.dart';
import '../features/calendar/weekly_review_screen.dart';
import '../features/cloud/cloud_sync_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/data_io/data_io_screen.dart';
import '../features/more/more_screen.dart';
import '../features/psychology/playbooks_screen.dart';
import '../features/psychology/psychology_screen.dart';
import '../features/risk/accounts_screen.dart';
import '../features/risk/domain/risk_models.dart';
import '../features/risk/position_calculator_screen.dart';
import '../features/tags/tags_screen.dart';
import '../features/trades/application/trades_controller.dart';
import '../features/trades/domain/trade_models.dart';
import '../features/trades/trade_detail_screen.dart';
import '../features/trades/trade_form_screen.dart';
import '../features/trades/trades_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/home',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/trades',
                builder: (context, state) => const TradesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/calendar',
                builder: (context, state) => const CalendarScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/analytics',
                builder: (context, state) => const AnalyticsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(path: '/more', builder: (context, state) => const MoreScreen()),
      GoRoute(
        path: '/calendar/day/:dateKey',
        builder: (context, state) =>
            DailyReviewScreen(dateKey: state.pathParameters['dateKey']!),
      ),
      GoRoute(
        path: '/calendar/week/:weekStartKey',
        builder: (context, state) => WeeklyReviewScreen(
          weekStartKey: state.pathParameters['weekStartKey']!,
        ),
      ),
      GoRoute(path: '/tags', builder: (context, state) => const TagsScreen()),
      GoRoute(
        path: '/psychology',
        builder: (context, state) => const PsychologyScreen(),
      ),
      GoRoute(
        path: '/playbooks',
        builder: (context, state) => const PlaybooksScreen(),
      ),
      GoRoute(
        path: '/accounts',
        builder: (context, state) => const AccountsScreen(),
      ),
      GoRoute(
        path: '/calculator',
        builder: (context, state) => const PositionCalculatorScreen(),
      ),
      GoRoute(
        path: '/data-io',
        builder: (context, state) => const DataIoScreen(),
      ),
      GoRoute(
        path: '/cloud',
        builder: (context, state) => const CloudSyncScreen(),
      ),
      GoRoute(
        path: '/trades/new',
        builder: (context, state) => TradeFormScreen(
          prefill: state.extra is TradePrefillArgs
              ? state.extra as TradePrefillArgs
              : null,
        ),
      ),
      GoRoute(
        path: '/trades/:id',
        builder: (context, state) =>
            TradeDetailScreen(tradeId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/trades/:id/edit',
        builder: (context, state) => _EditTradeLoader(
          tradeId: state.pathParameters['id']!,
          initialTrade: state.extra is TradeRecord
              ? state.extra as TradeRecord
              : null,
        ),
      ),
    ],
  );
});

class _EditTradeLoader extends ConsumerWidget {
  const _EditTradeLoader({required this.tradeId, this.initialTrade});

  final String tradeId;
  final TradeRecord? initialTrade;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trade = initialTrade ?? ref.watch(tradeByIdProvider(tradeId));
    if (trade == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit Trade')),
        body: const Center(child: Text('Trade not found.')),
      );
    }
    return TradeFormScreen(existingTrade: trade);
  }
}

class _AppShell extends StatefulWidget {
  const _AppShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _tabCtrl;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  int _lastIndex = 0;

  @override
  void initState() {
    super.initState();
    _lastIndex = widget.navigationShell.currentIndex;
    _tabCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 170),
      value: 1,
    );
    final curved = CurvedAnimation(
      parent: _tabCtrl,
      curve: Curves.easeOutCubic,
    );
    _fade = Tween<double>(begin: 0.86, end: 1).animate(curved);
    _scale = Tween<double>(begin: 0.988, end: 1).animate(curved);
  }

  @override
  void didUpdateWidget(covariant _AppShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextIndex = widget.navigationShell.currentIndex;
    if (nextIndex != _lastIndex) {
      _lastIndex = nextIndex;
      if (!MediaQuery.disableAnimationsOf(context)) {
        _tabCtrl.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final navigationShell = widget.navigationShell;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      extendBody: true,
      body: reduceMotion
          ? navigationShell
          : FadeTransition(
              opacity: _fade,
              child: ScaleTransition(scale: _scale, child: navigationShell),
            ),
      bottomNavigationBar: MediaQuery.viewInsetsOf(context).bottom > 0
          ? null
          : Consumer(
              builder: (context, ref, _) => FloatingNavDock(
                blur: ref.watch(dockBlurProvider),
                currentIndex: const [0, 1, 1, 2][navigationShell.currentIndex],
                onSelectTab: (tab) {
                  final index = tab == 2 ? 3 : tab;
                  navigationShell.goBranch(
                    index,
                    initialLocation: index == navigationShell.currentIndex,
                  );
                },
              ),
            ),
    );
  }
}
