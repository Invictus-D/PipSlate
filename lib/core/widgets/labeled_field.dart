import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Telegram / iOS style static label placed cleanly above a borderless filled
/// input or dropdown so labels never clip or float awkwardly on the top edge.
class LabeledField extends StatelessWidget {
  const LabeledField({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 5),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: context.colors.textMuted,
            ),
          ),
        ),
        child,
      ],
    );
  }
}
