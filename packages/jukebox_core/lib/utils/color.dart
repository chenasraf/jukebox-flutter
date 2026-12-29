import 'package:material_ui/material_ui.dart';

/// Parse a `#RRGGBB` / `RRGGBB` (or `#AARRGGBB`) hex string into a [Color],
/// or null when the string is empty or malformed.
Color? parseHexColor(String? hex) {
  if (hex == null || hex.isEmpty) return null;
  var h = hex.replaceFirst('#', '');
  if (h.length == 6) h = 'FF$h';
  final value = int.tryParse(h, radix: 16);
  return value != null ? Color(value) : null;
}

/// Black or white over [background], whichever it can carry.
Color inkOn(Color background) =>
    background.computeLuminance() > 0.5 ? Colors.black87 : Colors.white;
