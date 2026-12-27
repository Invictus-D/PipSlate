import 'package:material_ui/material_ui.dart';

/// Curated tag color palette tuned for high contrast in both Dark & Light modes.
const List<String> kTagPaletteHex = [
  '#10B981', // Emerald
  '#3B82F6', // Blue
  '#8B5CF6', // Violet
  '#06B6D4', // Cyan
  '#F59E0B', // Amber
  '#EF4444', // Coral Red
  '#EC4899', // Pink
  '#64748B', // Slate
];

Color parseHexColor(String? hex, {Color fallback = const Color(0xFF3B82F6)}) {
  if (hex == null || hex.trim().isEmpty) return fallback;
  var cleaned = hex.trim().replaceFirst('#', '');
  if (cleaned.length == 6) cleaned = 'FF$cleaned';
  if (cleaned.length != 8) return fallback;
  final parsed = int.tryParse(cleaned, radix: 16);
  if (parsed == null) return fallback;
  return Color(parsed);
}
