import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_glass_dropdown.dart';
import '../../core/widgets/compact_capsule_switcher.dart';
import '../../core/widgets/blur_pill.dart';
import '../../core/widgets/glass_pill_button.dart';
import '../../core/widgets/labeled_field.dart';
import '../risk/application/risk_controller.dart';
import '../risk/domain/risk_models.dart';
import 'application/cloud_controller.dart';
import 'domain/broker_adapter.dart';
import 'domain/cloud_models.dart';

/// Phase 8 Auth, Cloud Sync & Broker API Automation screen:
/// - Tab 1: Account & Auth (Supabase setup, Login/SignUp/Reset, User Preferences, Privacy/Delete)
/// - Tab 2: Cloud Sync (First-login migration, Sync Now, Screenshot Storage, Logs)
/// - Tab 3: Broker API (Read-only adapter setup with encrypted Keystore storage & reconciliation logs)
class CloudSyncScreen extends ConsumerWidget {
  const CloudSyncScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Cloud Sync & Broker APIs'),
          bottom: const CapsuleTabBar(
            tabs: ['Account', 'Cloud Sync', 'Broker API'],
            maxWidth: 320,
          ),
        ),
        body: const TabBarView(
          children: [_AccountAuthTab(), _CloudSyncTab(), _BrokerApiTab()],
        ),
      ),
    );
  }
}

class _AccountAuthTab extends ConsumerStatefulWidget {
  const _AccountAuthTab();

  @override
  ConsumerState<_AccountAuthTab> createState() => _AccountAuthTabState();
}

class _AccountAuthTabState extends ConsumerState<_AccountAuthTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final _urlCtrl = TextEditingController();
  final _anonKeyCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _isSignUp = false;
  bool _busy = false;

  static const _currencies = ['INR', 'USD', 'EUR', 'GBP'];
  static const _timezones = [
    'Asia/Kolkata',
    'UTC',
    'America/New_York',
    'Europe/London',
  ];

  @override
  void dispose() {
    _urlCtrl.dispose();
    _anonKeyCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _runAction(Future<void> Function() task, String okMsg) async {
    setState(() => _busy = true);
    try {
      await task();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(okMsg)));
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$err')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirmDeleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete journal data?'),
        content: const Text(
          'This removes your cloud records (if signed in), wipes local journal '
          'data, and clears encrypted API keys from this device. Export a ZIP '
          'backup first. Your sign-in account remains active.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: context.colors.loss,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete Journal Data'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _runAction(
      () => ref.read(cloudSessionProvider.notifier).deleteAccountAndWipeLocal(),
      'Journal data cleared. Sign-in account retained.',
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final c = context.colors;
    final session = ref.watch(cloudSessionProvider);
    final prefs = ref.watch(userPreferencesProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
      children: [
        // Supabase Backend Connection Setup.
        if (!session.isConfigured)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Connect Supabase Backend',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Optional — app works 100% offline. Enter your Supabase project '
                  'URL & anon key (stored encrypted on device) to enable Auth & Sync.',
                  style: TextStyle(fontSize: 12, color: c.textMuted),
                ),
                const SizedBox(height: 12),
                LabeledField(
                  label: 'Supabase Project URL',
                  child: TextField(
                    controller: _urlCtrl,
                    decoration: const InputDecoration(
                      hintText: 'https://xxxx.supabase.co',
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                LabeledField(
                  label: 'Anon / Publishable Key',
                  child: TextField(
                    controller: _anonKeyCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(
                      hintText: 'Paste anon key',
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: GlassPillButton(
                    height: 46,
                    label: 'Save & Connect',
                    onPressed: _busy
                        ? null
                        : () => _runAction(
                            () => ref
                                .read(cloudSessionProvider.notifier)
                                .configureSupabase(
                                  url: _urlCtrl.text,
                                  anonKey: _anonKeyCtrl.text,
                                ),
                            'Supabase backend connected.',
                          ),
                  ),
                ),
              ],
            ),
          )
        else if (!session.isSignedIn)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isSignUp ? 'Create Cloud Account' : 'Sign In to Sync',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                LabeledField(
                  label: 'Email',
                  child: TextField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      hintText: 'you@example.com',
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                LabeledField(
                  label: 'Password',
                  child: TextField(
                    controller: _passwordCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(
                      hintText: 'Enter password',
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _busy
                        ? null
                        : () => _runAction(
                            () => _isSignUp
                                ? ref
                                      .read(cloudSessionProvider.notifier)
                                      .signUp(
                                        email: _emailCtrl.text,
                                        password: _passwordCtrl.text,
                                      )
                                : ref
                                      .read(cloudSessionProvider.notifier)
                                      .signIn(
                                        email: _emailCtrl.text,
                                        password: _passwordCtrl.text,
                                      ),
                            _isSignUp
                                ? 'Account created.'
                                : 'Signed in successfully.',
                          ),
                    child: Text(_isSignUp ? 'Sign Up' : 'Sign In'),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Flexible(
                      child: TextButton(
                        onPressed: () => setState(() => _isSignUp = !_isSignUp),
                        child: Text(
                          _isSignUp
                              ? 'Have an account? Sign In'
                              : 'Create Account',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const Spacer(),
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _emailCtrl,
                      builder: (_, value, _) => TextButton(
                        onPressed: _busy || value.text.trim().isEmpty
                            ? null
                            : () => _runAction(
                                () => ref
                                    .read(cloudSessionProvider.notifier)
                                    .resetPassword(value.text),
                                'Password reset email sent.',
                              ),
                        child: const Text('Reset Password'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          )
        else
          AppCard(
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: c.accentSoft,
                  child: Icon(Icons.person_rounded, color: c.accent),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        session.email ?? 'Signed In',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        session.email != null &&
                                (session.statusMessage ==
                                        'Connected as ${session.email}' ||
                                    session.statusMessage ==
                                        'Signed in as ${session.email}')
                            ? 'Connected'
                            : session.statusMessage,
                        style: TextStyle(fontSize: 11, color: c.textMuted),
                      ),
                    ],
                  ),
                ),
                OutlinedButton(
                  onPressed: _busy
                      ? null
                      : () => _runAction(
                          () =>
                              ref.read(cloudSessionProvider.notifier).signOut(),
                          'Signed out.',
                        ),
                  child: const Text('Logout'),
                ),
              ],
            ),
          ),

        const SizedBox(height: 14),

        // User Profile Preferences (synced across devices).
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'User Preferences & Charge Presets',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: LabeledField(
                      label: 'Base Currency',
                      child: AppGlassDropdown<String>(
                        isExpanded: true,
                        initialValue: _currencies.contains(prefs.baseCurrency)
                            ? prefs.baseCurrency
                            : 'USD',
                        items: _currencies
                            .map(
                              (v) => DropdownMenuItem(value: v, child: Text(v)),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            ref
                                .read(userPreferencesProvider.notifier)
                                .update(prefs.copyWith(baseCurrency: v));
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: LabeledField(
                      label: 'Timezone',
                      child: AppGlassDropdown<String>(
                        isExpanded: true,
                        initialValue: _timezones.contains(prefs.timezone)
                            ? prefs.timezone
                            : 'UTC',
                        items: _timezones
                            .map(
                              (v) => DropdownMenuItem(value: v, child: Text(v)),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            ref
                                .read(userPreferencesProvider.notifier)
                                .update(prefs.copyWith(timezone: v));
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Default Risk % / Trade',
                      style: TextStyle(fontSize: 12, color: c.textMuted),
                    ),
                  ),
                  Text(
                    '${prefs.defaultRiskPct.toStringAsFixed(1)}%',
                    style: tabularStyle(
                      TextStyle(fontWeight: FontWeight.w700, color: c.accent),
                    ),
                  ),
                ],
              ),
              Slider(
                value: prefs.defaultRiskPct.clamp(0.25, 5.0),
                min: 0.25,
                max: 5.0,
                divisions: 19,
                activeColor: c.accent,
                onChanged: (v) => ref
                    .read(userPreferencesProvider.notifier)
                    .update(prefs.copyWith(defaultRiskPct: v)),
              ),
              Text(
                'Default charge preset: Commission ${prefs.defaultBrokerage.toStringAsFixed(0)} '
                '${prefs.baseCurrency}',
                style: tabularStyle(
                  TextStyle(fontSize: 11, color: c.textMuted),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Data Privacy, Export & Account Deletion.
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Data Privacy & Controls',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => context.push('/data-io'),
                  icon: const Icon(Icons.download_rounded, size: 18),
                  label: const Text('Export All Data / ZIP Backup'),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: c.lossSoft,
                    foregroundColor: c.loss,
                    side: BorderSide.none,
                  ),
                  onPressed: _busy ? null : _confirmDeleteAccount,
                  icon: const Icon(Icons.delete_forever_outlined, size: 18),
                  label: const Text('Delete Journal & Wipe Local Data'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CloudSyncTab extends ConsumerWidget {
  const _CloudSyncTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final session = ref.watch(cloudSessionProvider);
    final logs = ref.watch(syncLogsProvider);

    final statusColor = switch (session.syncStatus) {
      SyncStateStatus.synced => c.profit,
      SyncStateStatus.syncing => c.accent,
      SyncStateStatus.error => c.loss,
      _ => c.textMuted,
    };

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Cloud Sync Status',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(width: 8),
                  BlurPill(
                    sigma: 0,
                    showBorder: false,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    child: Text(
                      session.syncStatus.name.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                session.statusMessage,
                style: TextStyle(fontSize: 13, color: c.textSecondary),
              ),
              if (session.lastSyncedAt != null) ...[
                const SizedBox(height: 4),
                Text(
                  'Last sync: ${AppFormatters.dateTime(session.lastSyncedAt!)}',
                  style: tabularStyle(
                    TextStyle(fontSize: 11, color: c.textMuted),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed:
                      (!session.isSignedIn ||
                          session.syncStatus == SyncStateStatus.syncing)
                      ? null
                      : () async {
                          try {
                            await ref
                                .read(cloudSessionProvider.notifier)
                                .syncNow();
                          } catch (err) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Sync failed: $err')),
                            );
                          }
                        },
                  icon: const Icon(Icons.sync_rounded, size: 18),
                  label: Text(
                    session.lastSyncedAt == null
                        ? 'Migrate Local Data & Sync Now'
                        : 'Sync Now',
                  ),
                ),
              ),
              if (!session.isSignedIn)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Connect Supabase and sign in under the Account tab to sync across devices.',
                    style: TextStyle(fontSize: 11, color: c.textMuted),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'SYNC ACTIVITY & ERROR LOG',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.7,
            color: c.textMuted,
          ),
        ),
        const SizedBox(height: 8),
        if (logs.isEmpty)
          AppCard(
            child: Text(
              'No sync runs yet.',
              style: TextStyle(fontSize: 13, color: c.textMuted),
            ),
          )
        else
          for (final log in logs) ...[
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    log.success
                        ? Icons.check_circle_outline_rounded
                        : Icons.error_outline_rounded,
                    size: 18,
                    color: log.success ? c.profit : c.loss,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${log.source} • ${AppFormatters.dateTime(log.timestamp)}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          log.message,
                          style: TextStyle(
                            fontSize: 11,
                            color: c.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
      ],
    );
  }
}

class _BrokerTarget extends Notifier<String?> {
  @override
  String? build() => null;
  void choose(String? id) => state = id;
}

final _brokerTarget = NotifierProvider<_BrokerTarget, String?>(
  _BrokerTarget.new,
);

class _BrokerApiTab extends ConsumerWidget {
  const _BrokerApiTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final connections = ref.watch(brokerConnectionsProvider);
    final accounts =
        (ref.watch(accountsStreamProvider).value ?? const <AccountModel>[])
            .where((a) => a.marketType == 'crypto')
            .toList();
    final selected = ref.watch(_brokerTarget);
    final account =
        accounts.where((a) => a.id == selected).firstOrNull ??
        accounts.firstOrNull;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
      children: [
        Text(
          'Import completed spot trades',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Text(
          'Use a dedicated crypto account. For Forex and CFD, import your MT4 or MT5 statement under Data. Fees paid in a third asset require a converted file.',
          style: TextStyle(color: c.textSecondary),
        ),
        const SizedBox(height: 14),
        if (account == null)
          const Text('Create a Crypto account to enable sync.')
        else
          LabeledField(
            label: 'Destination account',
            child: AppGlassDropdown<String>(
              isExpanded: true,
              initialValue: account.id,
              items: [
                for (final a in accounts)
                  DropdownMenuItem(
                    value: a.id,
                    child: Text('${a.name} · ${a.currency}'),
                  ),
              ],
              onChanged: (v) => ref.read(_brokerTarget.notifier).choose(v),
            ),
          ),
        const SizedBox(height: 14),
        for (final adapter
            in BrokerAdapterRegistry.adapters
                .whereType<BinanceReadOnlyAdapter>()) ...[
          _BrokerAdapterCard(
            adapter: adapter,
            config: connections[adapter.providerId],
            targetAccountId: account?.id,
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _BrokerAdapterCard extends ConsumerStatefulWidget {
  const _BrokerAdapterCard({
    required this.adapter,
    required this.config,
    required this.targetAccountId,
  });

  final BrokerAdapter adapter;
  final BrokerConnectionConfig? config;
  final String? targetAccountId;

  @override
  ConsumerState<_BrokerAdapterCard> createState() => _BrokerAdapterCardState();
}

class _BrokerAdapterCardState extends ConsumerState<_BrokerAdapterCard> {
  bool _syncing = false;

  BrokerAdapter get adapter => widget.adapter;
  BrokerConnectionConfig? get config => widget.config;
  String? get targetAccountId => widget.targetAccountId;

  Future<void> _openCredentialsDialog(BuildContext context) async {
    final ctrls = {
      for (final f in adapter.requiredFields)
        f.key: TextEditingController(text: config?.credentials[f.key] ?? ''),
    };

    var saving = false;
    String? dialogError;
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('Connect ${adapter.displayName}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  adapter.authMethodLabel,
                  style: TextStyle(fontSize: 12, color: ctx.colors.textMuted),
                ),
                const SizedBox(height: 12),
                for (final f in adapter.requiredFields) ...[
                  LabeledField(
                    label: f.label,
                    child: TextField(
                      controller: ctrls[f.key],
                      obscureText: f.isSecret,
                      enabled: !saving,
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                if (dialogError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      dialogError!,
                      style: TextStyle(fontSize: 12, color: ctx.colors.loss),
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving
                  ? null
                  : () => Navigator.of(dialogCtx).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      setDialogState(() {
                        saving = true;
                        dialogError = null;
                      });
                      final creds = {
                        for (final e in ctrls.entries)
                          e.key: e.value.text.trim(),
                      };
                      try {
                        await ref
                            .read(brokerConnectionsProvider.notifier)
                            .saveCredentials(adapter, creds);
                        if (dialogCtx.mounted) {
                          Navigator.of(dialogCtx).pop(true);
                        }
                      } catch (e) {
                        if (dialogCtx.mounted) {
                          setDialogState(() {
                            saving = false;
                            dialogError = '$e';
                          });
                        }
                      }
                    },
              child: saving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Save Encrypted'),
            ),
          ],
        ),
      ),
    );

    Future<void>.delayed(const Duration(milliseconds: 300), () {
      for (final ctrl in ctrls.values) {
        ctrl.dispose();
      }
    });

    if (saved != true || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${adapter.displayName} credentials saved securely.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final connected = config?.connected == true;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      adapter.displayName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${adapter.region} • ${adapter.authMethodLabel}',
                      style: TextStyle(fontSize: 11, color: c.textMuted),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: connected ? c.profitSoft : c.surfaceElevated,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  connected ? 'SAVED' : 'NOT SET',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: connected ? c.profit : c.textMuted,
                  ),
                ),
              ),
            ],
          ),
          if (config?.lastError != null) ...[
            const SizedBox(height: 8),
            Text(
              config!.lastError!,
              style: TextStyle(fontSize: 11, color: c.loss),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _openCredentialsDialog(context),
                  child: Text(connected ? 'Update Keys' : 'Setup Keys'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  onPressed: (!connected || targetAccountId == null || _syncing)
                      ? null
                      : () async {
                          setState(() => _syncing = true);
                          try {
                            await ref
                                .read(brokerConnectionsProvider.notifier)
                                .runBrokerSync(
                                  adapter: adapter,
                                  targetAccountId: targetAccountId!,
                                );
                          } catch (err) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(
                              context,
                            ).showSnackBar(SnackBar(content: Text('$err')));
                          } finally {
                            if (mounted) setState(() => _syncing = false);
                          }
                        },
                  icon: _syncing
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.sync_rounded, size: 16),
                  label: Text(_syncing ? 'Syncing...' : 'Sync Now'),
                ),
              ),
              if (connected) ...[
                const SizedBox(width: 4),
                IconButton(
                  tooltip: 'Disconnect',
                  onPressed: () => ref
                      .read(brokerConnectionsProvider.notifier)
                      .disconnect(adapter.providerId),
                  icon: Icon(Icons.link_off_rounded, color: c.loss, size: 18),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
