import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../settings/theme_controller.dart';
import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/trade_math.dart';
import '../../../core/widgets/blur_pill.dart';
import '../domain/trade_models.dart';

/// Full-screen pinch-to-zoom chart screenshot gallery showcasing our selective
/// frosted Blur Pill overlays over chart images.
class ScreenshotViewerPage extends ConsumerStatefulWidget {
  const ScreenshotViewerPage({
    required this.trade,
    required this.initialIndex,
    super.key,
  });

  final TradeRecord trade;
  final int initialIndex;

  static Future<void> open(
    BuildContext context, {
    required TradeRecord trade,
    int initialIndex = 0,
  }) {
    return Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) =>
            ScreenshotViewerPage(trade: trade, initialIndex: initialIndex),
      ),
    );
  }

  @override
  ConsumerState<ScreenshotViewerPage> createState() =>
      _ScreenshotViewerPageState();
}

class _ScreenshotViewerPageState extends ConsumerState<ScreenshotViewerPage> {
  late final PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(
      0,
      widget.trade.attachments.isEmpty
          ? 0
          : widget.trade.attachments.length - 1,
    );
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final blur = ref.watch(dockBlurProvider);
    final trade = widget.trade;
    final attachments = trade.attachments;
    final isLong = trade.direction == TradeDirection.long;
    final current = attachments.isEmpty ? null : attachments[_currentIndex];
    final r = trade.rMultiple;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          if (attachments.isEmpty)
            const Center(
              child: Text(
                'No chart screenshots attached.',
                style: TextStyle(color: Colors.white70),
              ),
            )
          else
            PageView.builder(
              controller: _pageController,
              itemCount: attachments.length,
              onPageChanged: (idx) => setState(() => _currentIndex = idx),
              itemBuilder: (context, index) {
                final att = attachments[index];
                return _AdaptiveScreenshot(
                  key: ValueKey(att.filePath),
                  attachment: att,
                );
              },
            ),

          // Top frosted Blur Pill overlays: Symbol + Direction, and Close button.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: [
                    Flexible(
                      child: BlurPill(
                        sigma: 0,
                        elevated: true,
                        showBorder: false,
                        backgroundColor:
                            blur &&
                                !MediaQuery.disableAnimationsOf(context) &&
                                !MediaQuery.highContrastOf(context)
                            ? const Color(0xB8181B20)
                            : const Color(0xFF1E2126),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                trade.symbol,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              isLong ? 'LONG' : 'SHORT',
                              style: TextStyle(
                                color: isLong ? c.profit : c.loss,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    BlurPill(
                      sigma: 0,
                      elevated: true,
                      showBorder: false,
                      backgroundColor:
                          blur &&
                              !MediaQuery.disableAnimationsOf(context) &&
                              !MediaQuery.highContrastOf(context)
                          ? const Color(0xB8181B20)
                          : const Color(0xFF1E2126),
                      padding: const EdgeInsets.all(8),
                      onTap: () => Navigator.of(context).pop(),
                      child: const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Bottom frosted Blur Pill overlays: P&L/R badge + kind/counter.
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (current?.caption != null &&
                        current!.caption!.trim().isNotEmpty) ...[
                      BlurPill(
                        sigma: 0,
                        elevated: true,
                        showBorder: false,
                        backgroundColor:
                            blur &&
                                !MediaQuery.disableAnimationsOf(context) &&
                                !MediaQuery.highContrastOf(context)
                            ? const Color(0xB8181B20)
                            : const Color(0xFF1E2126),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: Text(
                          current.caption!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: BlurPill(
                            sigma: 0,
                            elevated: true,
                            showBorder: false,
                            backgroundColor:
                                blur &&
                                    !MediaQuery.disableAnimationsOf(context) &&
                                    !MediaQuery.highContrastOf(context)
                                ? const Color(0xB8181B20)
                                : const Color(0xFF1E2126),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    AppFormatters.amount(
                                      trade.netPnl,
                                      showSign: true,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: tabularStyle(
                                      TextStyle(
                                        color: trade.netPnl > 0
                                            ? c.profit
                                            : trade.netPnl < 0
                                            ? c.loss
                                            : Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                                if (r != null) ...[
                                  const SizedBox(width: 8),
                                  Text(
                                    AppFormatters.rMultiple(r),
                                    style: tabularStyle(
                                      const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        if (attachments.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Flexible(
                            child: BlurPill(
                              sigma: 0,
                              elevated: true,
                              showBorder: false,
                              backgroundColor:
                                  blur &&
                                      !MediaQuery.disableAnimationsOf(
                                        context,
                                      ) &&
                                      !MediaQuery.highContrastOf(context)
                                  ? const Color(0xB8181B20)
                                  : const Color(0xFF1E2126),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              child: Text(
                                '${current!.kind.label}  •  ${_currentIndex + 1}/${attachments.length}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: tabularStyle(
                                  const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Decode no more than the physical viewport initially. Upgrade to the original
// resolution after pinch zoom, retaining the existing 4x viewer and original file.
class _AdaptiveScreenshot extends StatefulWidget {
  const _AdaptiveScreenshot({required this.attachment, super.key});
  final TradeAttachmentModel attachment;

  @override
  State<_AdaptiveScreenshot> createState() => _AdaptiveScreenshotState();
}

class _AdaptiveScreenshotState extends State<_AdaptiveScreenshot> {
  final _transform = TransformationController();
  bool _fullResolution = false;

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final file = File(widget.attachment.filePath);
    final ratio = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final original = FileImage(file);
        final width = (constraints.maxWidth * ratio).ceil().clamp(1, 4096);
        final height = (constraints.maxHeight * ratio).ceil().clamp(1, 4096);
        final ImageProvider provider = _fullResolution
            ? original
            : ResizeImage(original, width: width, height: height, policy: ResizeImagePolicy.fit);
        return InteractiveViewer(
          transformationController: _transform,
          minScale: 1.0,
          maxScale: 4.0,
          onInteractionEnd: (_) {
            final zoomed = _transform.value.getMaxScaleOnAxis() > 1.05;
            if (zoomed != _fullResolution) {
              setState(() => _fullResolution = zoomed);
            }
          },
          child: Center(
            child: Image(
              image: provider,
              fit: BoxFit.contain,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.broken_image_outlined, color: Colors.white54, size: 48),
                  const SizedBox(height: 8),
                  Text(
                    'Image not found on device\n${widget.attachment.kind.label}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
