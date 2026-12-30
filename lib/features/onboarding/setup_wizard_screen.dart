import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/compact_capsule_switcher.dart';
import '../data_io/data_io_screen.dart';
import '../risk/application/risk_controller.dart';
import '../risk/domain/risk_models.dart';
import '../settings/profile_controller.dart';
import '../settings/theme_controller.dart';
import '../settings/widgets/accent_swatch_row.dart';
import '../splash/splash_screen.dart';
import '../trades/application/trades_controller.dart';

class SetupWizardScreen extends ConsumerStatefulWidget {
  const SetupWizardScreen({super.key});

  @override
  ConsumerState<SetupWizardScreen> createState() => _SetupWizardScreenState();
}

class _SetupWizardScreenState extends ConsumerState<SetupWizardScreen> {
  static const _styles = ['Scalper', 'Intraday', 'Swing', 'Positional'];
  static const _marketTypes = <String, String>{
    'cfd': 'CFD',
    'forex': 'Forex',
    'crypto': 'Crypto',
  };
  static const _defaultBrokers = [
    'Binance',
    'Exness',
    'Bybit',
    'Delta Exchange',
    'Interactive Brokers',
    'Pepperstone',
    'IC Markets',
    'MetaTrader 5',
  ];
  static const _defaultTags = [
    'Breakout',
    'Pullback',
    'VWAP Bounce',
    'Reversal',
    'Momentum',
    'ICT / SMC',
    'Opening Range',
    'Swing Base',
  ];

  int _step = 1;
  static const _totalSteps = 4;
  bool _saving = false;

  final _nameCtrl = TextEditingController();
  final _accountCtrl = TextEditingController(text: 'Main Trading Account');
  final _capitalCtrl = TextEditingController(text: '10000');
  final _customBrokerCtrl = TextEditingController();

  String? _avatarPath;
  String _style = 'Intraday';
  String _marketType = 'cfd';
  String _currency = 'USD';
  double _capital = 10000;
  double _dailyLossPct = 2.0;
  double _tradeRiskPct = 1.0;
  String? _backupFileName;

  final List<String> _allBrokers = List<String>.from(_defaultBrokers);
  final Set<String> _selectedBrokers = {'Binance', 'Exness'};
  final Set<String> _customBrokers = {};
  final Set<String> _selectedTags = {'Breakout', 'Pullback', 'VWAP Bounce'};

  @override
  void dispose() {
    _nameCtrl.dispose();
    _accountCtrl.dispose();
    _capitalCtrl.dispose();
    _customBrokerCtrl.dispose();
    super.dispose();
  }

  String _formatMoney(double amount) {
    final rounded = amount.round();
    if (_currency == 'INR') {
      return NumberFormat.currency(
        locale: 'en_IN',
        symbol: '₹',
        decimalDigits: 0,
      ).format(rounded);
    }
    return NumberFormat.currency(
      locale: 'en_US',
      symbol: '\$',
      decimalDigits: 0,
    ).format(rounded);
  }

  String get _riskBadgeText {
    if (_dailyLossPct <= 2.5 && _tradeRiskPct <= 1.25) {
      return 'Disciplined Profile';
    }
    if (_dailyLossPct <= 5.0 && _tradeRiskPct <= 2.5) {
      return 'Balanced Risk';
    }
    return 'Aggressive Risk';
  }

  Future<void> _pickAvatarFromGallery() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );
      if (picked != null && mounted) {
        final permanentPath = await persistAvatarFile(picked.path);
        if (!mounted) return;
        setState(() => _avatarPath = permanentPath);
        _showSnack('Profile photo updated');
      }
    } catch (_) {
      if (mounted) _showSnack('Could not open gallery');
    }
  }

  Future<void> _restoreBackup() async {
    try {
      final picked = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['zip', 'json'],
      );
      if (picked == null) return;
      setState(() {
        _saving = true;
        _backupFileName = picked.name;
      });
      final bytes = await picked.readAsBytes();
      await ref
          .read(dataIoServiceProvider)
          .restoreFromBackupBytes(bytes: bytes, fileName: picked.name);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(kSetupCompleteKey, true);
      if (!mounted) return;
      _showSnack('Restored ${picked.name}');
      context.go('/home');
    } catch (e) {
      if (mounted) _showSnack('Restore failed: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _addCustomBroker() {
    final name = _customBrokerCtrl.text.trim();
    if (name.isEmpty) return;
    final existing = _allBrokers.firstWhere(
      (b) => b.toLowerCase() == name.toLowerCase(),
      orElse: () => '',
    );
    setState(() {
      if (existing.isNotEmpty) {
        _selectedBrokers.add(existing);
      } else {
        _allBrokers.add(name);
        _customBrokers.add(name);
        _selectedBrokers.add(name);
      }
      _customBrokerCtrl.clear();
    });
  }

  Future<void> _finishAndOpenApp({bool skipWithDefaults = false}) async {
    setState(() => _saving = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(kSetupCompleteKey, true);
      if (!skipWithDefaults) {
        await ref.read(traderProfileProvider.notifier).save(
              name: _nameCtrl.text.trim().isEmpty
                  ? 'Trader'
                  : _nameCtrl.text.trim(),
              style: _style,
              avatarPath: _avatarPath,
            );
        await prefs.setStringList(
          'pipslate_selected_brokers',
          _selectedBrokers.toList(),
        );
        await prefs.setStringList(
          'pipslate_selected_tags',
          _selectedTags.toList(),
        );

        // Ensure initial seeding completes before creating/updating account
        // so bootstrap never races and adds extra accounts afterward.
        await ref.read(bootstrapProvider.future);
        final existingAccounts = await ref
            .read(accountRepositoryProvider)
            .watchAccounts()
            .first;
        final existingPrimary = existingAccounts.isEmpty
            ? null
            : existingAccounts.first;

        // Create or update the trader's primary account in Drift DB.
        final now = DateTime.now().toUtc();
        final accountName = _accountCtrl.text.trim().isEmpty
            ? 'Main Trading Account'
            : _accountCtrl.text.trim();
        final maxTrades = _tradeRiskPct <= 0
            ? 1
            : (_dailyLossPct / _tradeRiskPct).floor().clamp(1, 99);
        final dailyLossAmount = (_capital * _dailyLossPct) / 100.0;
        final account = AccountModel(
          id: existingPrimary?.id ?? const Uuid().v4(),
          name: accountName,
          broker: _selectedBrokers.isEmpty ? null : _selectedBrokers.first,
          marketType: _marketType,
          currency: _currency,
          startingBalance: _capital < 0 ? 0 : _capital,
          dailyLossLimit: dailyLossAmount,
          dailyLossLimitPct: _dailyLossPct,
          maxTradesPerDay: maxTrades,
          defaultRiskPct: _tradeRiskPct,
          createdAt: existingPrimary?.createdAt ?? now,
          updatedAt: now,
        );
        await ref.read(accountRepositoryProvider).saveAccount(account);
      }
      if (!mounted) return;
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/home');
      }
    } catch (e) {
      if (mounted) _showSnack('Could not save setup: $e');
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final brightness = Theme.of(context).brightness;
    final accent = ref.watch(accentColorProvider);
    final onAccent = accent.onColorFor(brightness);

    return PopScope(
      canPop: _step == 1,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _step > 1) {
          setState(() => _step--);
        }
      },
      child: Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    width: 40,
                    height: 40,
                    child: _step > 1
                        ? IconButton(
                            onPressed: () => setState(() => _step--),
                            icon: Icon(
                              Icons.arrow_back_rounded,
                              color: c.textPrimary,
                            ),
                          )
                        : null,
                  ),
                  Row(
                    children: List.generate(_totalSteps, (idx) {
                      final n = idx + 1;
                      final isActive = n == _step;
                      final isDone = n < _step;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 240),
                        margin: const EdgeInsets.symmetric(horizontal: 3.5),
                        height: 6,
                        width: isActive ? 24 : 6,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          color: isActive
                              ? c.accent
                              : isDone
                                  ? c.accent.withValues(alpha: 0.55)
                                  : c.border,
                        ),
                      );
                    }),
                  ),
                  SizedBox(
                    width: 38,
                    child: Text(
                      '$_step / $_totalSteps',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: c.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Body
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 240),
                  child: KeyedSubtree(
                    key: ValueKey(_step),
                    child: switch (_step) {
                      1 => _buildStep1(c, onAccent),
                      2 => _buildStep2(c),
                      3 => _buildStep3(c, onAccent),
                      _ => _buildStep4(c),
                    },
                  ),
                ),
              ),
            ),

            // Bottom CTA
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _saving
                          ? null
                          : () {
                              if (_step < _totalSteps) {
                                setState(() => _step++);
                              } else {
                                _finishAndOpenApp();
                              }
                            },
                      style: FilledButton.styleFrom(
                        backgroundColor: c.accent,
                        foregroundColor: onAccent,
                        minimumSize: const Size.fromHeight(50),
                        shape: const StadiumBorder(),
                      ),
                      child: _saving
                          ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: onAccent,
                              ),
                            )
                          : Text(
                              _step == _totalSteps
                                  ? 'Launch PipSlate →'
                                  : 'Continue →',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                    ),
                  ),
                  if (_step < _totalSteps) ...[
                    const SizedBox(height: 6),
                    TextButton(
                      onPressed: _saving
                          ? null
                          : () => _finishAndOpenApp(skipWithDefaults: true),
                      child: Text(
                        'Skip setup & open app',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: c.textMuted,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _eyebrow(AppColors c, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: c.accentSoft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
          color: c.accent,
        ),
      ),
    );
  }

  Widget _avatarWidget(AppColors c, {double size = 68}) {
    final fallback = Icon(
      Icons.person_outline_rounded,
      size: size * 0.44,
      color: c.textMuted,
    );
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.34),
        color: c.surfaceElevated,
      ),
      clipBehavior: Clip.antiAlias,
      child: _avatarPath != null
          ? Image.file(
              File(_avatarPath!),
              fit: BoxFit.cover,
              cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).ceil(),
              cacheHeight: (size * MediaQuery.devicePixelRatioOf(context)).ceil(),
              errorBuilder: (_, _, _) => fallback,
            )
          : fallback,
    );
  }

  Widget _buildStep1(AppColors c, Color onAccent) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _eyebrow(c, 'Step 1 • Identity'),
        const SizedBox(height: 10),
        Text(
          'Welcome to PipSlate',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w800,
            color: c.textPrimary,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Set up your profile in 30 seconds, or restore your existing backup.',
          style: TextStyle(fontSize: 13, color: c.textMuted, height: 1.45),
        ),
        const SizedBox(height: 16),

        // Avatar (+ badge) side-by-side with Trader Name
        AppCard(
          child: Row(
            children: [
              GestureDetector(
                onTap: _pickAvatarFromGallery,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    _avatarWidget(c, size: 68),
                    Positioned(
                      right: -3,
                      bottom: -3,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: c.accent,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: c.surface, width: 2.5),
                        ),
                        child: Icon(
                          Icons.add_rounded,
                          size: 14,
                          color: onAccent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Trader Name',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: c.textMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(
                        hintText: 'e.g. Aarav',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Trading Style',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: c.textMuted,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _styles.map((s) {
                  return _pillChip(
                    c,
                    label: s,
                    selected: _style == s,
                    onTap: () => setState(() => _style = s),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Restore Backup (Step 1 only — borderless matte AppCard matching app theme)
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: c.accentSoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.cloud_download_outlined,
                  size: 19,
                  color: c.accent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Have a PipSlate backup?',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: c.textPrimary,
                      ),
                    ),
                    Text(
                      _backupFileName ?? 'Restore .zip or .json file',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.5, color: c.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: _saving ? null : _restoreBackup,
                style: OutlinedButton.styleFrom(
                  foregroundColor: c.accent,
                  backgroundColor: c.accentSoft,
                  minimumSize: const Size(0, 38),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  shape: const StadiumBorder(),
                  side: BorderSide.none,
                ),
                child: const Text(
                  'Restore',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStep2(AppColors c) {
    final dailyLoss = (_capital * _dailyLossPct) / 100.0;
    final tradeRisk = (_capital * _tradeRiskPct) / 100.0;
    final badgeColor = _riskBadgeText == 'Disciplined Profile'
        ? c.accent
        : _riskBadgeText == 'Balanced Risk'
            ? c.warning
            : c.loss;
    final badgeBg = _riskBadgeText == 'Disciplined Profile'
        ? c.accentSoft
        : _riskBadgeText == 'Balanced Risk'
            ? c.warningSoft
            : c.lossSoft;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _eyebrow(c, 'Step 2 • Risk Rules'),
        const SizedBox(height: 10),
        Text(
          'Set your safety rails',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w800,
            color: c.textPrimary,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Your daily loss limit and risk per trade update live as you tune these numbers.',
          style: TextStyle(fontSize: 13, color: c.textMuted, height: 1.45),
        ),
        const SizedBox(height: 16),

        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Account Name',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: c.textMuted,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _accountCtrl,
                decoration: const InputDecoration(
                  hintText: 'e.g. Main Account',
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Primary Market',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: c.textMuted,
                ),
              ),
              const SizedBox(height: 8),
              CompactCapsuleSwitcher<String>(
                height: 40,
                useBlur: ref.watch(dockBlurProvider),
                segments: [
                  for (final entry in _marketTypes.entries)
                    CapsuleSegment(value: entry.key, label: entry.value),
                ],
                selected: _marketType,
                onChanged: (m) => setState(() => _marketType = m),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        AppCard(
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
                          'Currency',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: c.textMuted,
                          ),
                        ),
                        const SizedBox(height: 8),
                        CompactCapsuleSwitcher<String>(
                          height: 44,
                          useBlur: ref.watch(dockBlurProvider),
                          segments: const [
                            CapsuleSegment(value: 'USD', label: '\$ USD'),
                            CapsuleSegment(value: 'INR', label: '₹ INR'),
                          ],
                          selected: _currency,
                          onChanged: (cur) => setState(() => _currency = cur),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Initial Balance',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: c.textMuted,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _capitalCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9.,]'),
                            ),
                          ],
                          onChanged: (v) {
                            final clean = v.replaceAll(',', '');
                            final parsed = double.tryParse(clean);
                            setState(
                              () => _capital =
                                  (parsed != null && parsed.isFinite && parsed >= 0)
                                      ? parsed
                                      : 0,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Max Daily Loss Limit',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: c.textMuted,
                    ),
                  ),
                  Text(
                    '${_dailyLossPct.toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: c.loss,
                    ),
                  ),
                ],
              ),
              Slider(
                min: 0.5,
                max: 10.0,
                divisions: 19,
                value: _dailyLossPct,
                activeColor: c.loss,
                onChanged: (v) => setState(() => _dailyLossPct = v),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Risk Per Trade',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: c.textMuted,
                    ),
                  ),
                  Text(
                    '${_tradeRiskPct.toStringAsFixed(2).replaceAll(RegExp(r'\.00$'), '.0')}%',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: c.accent,
                    ),
                  ),
                ],
              ),
              Slider(
                min: 0.25,
                max: 5.0,
                divisions: 19,
                value: _tradeRiskPct,
                onChanged: (v) => setState(() => _tradeRiskPct = v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: c.lossSoft,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LIVE DAILY LOSS LIMIT',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: c.textMuted,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _formatMoney(dailyLoss),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: c.loss,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'RISK / TRADE',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: c.textMuted,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        _formatMoney(tradeRisk),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: c.accent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerRight,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              _riskBadgeText,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: badgeColor,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStep3(AppColors c, Color onAccent) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _eyebrow(c, 'Step 3 • Defaults'),
        const SizedBox(height: 10),
        Text(
          'Choose brokers & setups',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w800,
            color: c.textPrimary,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Pick global brokers or add your own custom broker name below.',
          style: TextStyle(fontSize: 13, color: c.textMuted, height: 1.45),
        ),
        const SizedBox(height: 16),

        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'DEFAULT BROKERS',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: c.textMuted,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _allBrokers.map((broker) {
                  final selected = _selectedBrokers.contains(broker);
                  final isCustom = _customBrokers.contains(broker);
                  return _pillChip(
                    c,
                    label: broker,
                    selected: selected,
                    onTap: () {
                      setState(() {
                        if (selected) {
                          _selectedBrokers.remove(broker);
                        } else {
                          _selectedBrokers.add(broker);
                        }
                      });
                    },
                    onRemove: isCustom
                        ? () {
                            setState(() {
                              _allBrokers.remove(broker);
                              _customBrokers.remove(broker);
                              _selectedBrokers.remove(broker);
                            });
                          }
                        : null,
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _customBrokerCtrl,
                      onSubmitted: (_) => _addCustomBroker(),
                      decoration: const InputDecoration(
                        hintText: 'Add your broker name',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: _addCustomBroker,
                    style: FilledButton.styleFrom(
                      backgroundColor: c.accent,
                      foregroundColor: onAccent,
                      minimumSize: const Size(0, 48),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      shape: const StadiumBorder(),
                    ),
                    child: const Text(
                      '+ Add',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'STRATEGY & SETUP TAGS',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: c.textMuted,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _defaultTags.map((tag) {
                  final selected = _selectedTags.contains(tag);
                  return _pillChip(
                    c,
                    label: tag,
                    selected: selected,
                    onTap: () {
                      setState(() {
                        if (selected) {
                          _selectedTags.remove(tag);
                        } else {
                          _selectedTags.add(tag);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        AppCard(
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Selected defaults',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: c.textMuted,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  '${_selectedBrokers.length} broker${_selectedBrokers.length == 1 ? '' : 's'} • ${_selectedTags.length} tag${_selectedTags.length == 1 ? '' : 's'}',
                  textAlign: TextAlign.right,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: c.accent,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStep4(AppColors c) {
    final name = _nameCtrl.text.trim().isEmpty ? 'Trader' : _nameCtrl.text.trim();
    final account = _accountCtrl.text.trim().isEmpty
        ? 'Main Trading Account'
        : _accountCtrl.text.trim();
    final dailyLoss = (_capital * _dailyLossPct) / 100.0;
    final tradeRisk = (_capital * _tradeRiskPct) / 100.0;
    final maxTrades = _tradeRiskPct <= 0
        ? 1
        : (_dailyLossPct / _tradeRiskPct).floor().clamp(1, 99);
    final accent = ref.watch(accentColorProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _eyebrow(c, 'Step 4 • Preview'),
        const SizedBox(height: 10),
        Text(
          'First trade ready',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w800,
            color: c.textPrimary,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Review your PipSlate setup before launching your full trading journal.',
          style: TextStyle(fontSize: 13, color: c.textMuted, height: 1.45),
        ),
        const SizedBox(height: 16),

        AppCard(
          child: Column(
            children: [
              Row(
                children: [
                  _avatarWidget(c, size: 50),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "$name's Desk",
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: c.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$account • $_style',
                          style: TextStyle(fontSize: 12, color: c.textMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Divider(color: c.border, height: 1),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _metricBox(
                      c,
                      'Starting Capital',
                      _formatMoney(_capital),
                      c.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _metricBox(
                      c,
                      'Daily Loss Limit',
                      _formatMoney(dailyLoss),
                      c.loss,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _metricBox(
                      c,
                      'Risk / Trade',
                      _formatMoney(tradeRisk),
                      c.accent,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _metricBox(
                      c,
                      'Max Trades / Day',
                      '$maxTrades trade${maxTrades == 1 ? '' : 's'}',
                      c.textPrimary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'CONFIGURED & READY',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: c.textMuted,
                ),
              ),
              const SizedBox(height: 12),
              _checkRow(
                c,
                'Brokers: ${_selectedBrokers.isEmpty ? 'None selected' : _selectedBrokers.join(', ')}',
              ),
              const SizedBox(height: 9),
              _checkRow(
                c,
                'Tags: ${_selectedTags.isEmpty ? 'None selected' : _selectedTags.join(', ')}',
              ),
              const SizedBox(height: 9),
              _checkRow(c, 'Theme: ${accent.label}'),
              const SizedBox(height: 9),
              _checkRow(c, 'Risk alerts active before daily limit breach'),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Accent Color Chooser (Step 4 — live theme preview)
        AppCard(
          child: AccentSwatchRow(
            selected: accent,
            onChanged: (next) =>
                ref.read(accentColorProvider.notifier).setAccent(next),
          ),
        ),
      ],
    );
  }

  Widget _metricBox(
    AppColors c,
    String label,
    String value,
    Color valueColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: c.textMuted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _checkRow(AppColors c, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: c.accentSoft,
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.check_rounded, size: 13, color: c.accent),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(fontSize: 13, color: c.textPrimary),
          ),
        ),
      ],
    );
  }

  Widget _pillChip(
    AppColors c, {
    required String label,
    required bool selected,
    required VoidCallback onTap,
    VoidCallback? onRemove,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? c.accentSoft : c.surfaceElevated,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: selected ? c.accent : c.textPrimary,
              ),
            ),
            if (onRemove != null) ...[
              const SizedBox(width: 2),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onRemove,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(
                    Icons.close_rounded,
                    size: 14,
                    color: selected ? c.accent : c.textMuted,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
