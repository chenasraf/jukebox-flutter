import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:jukebox/theme/app_theme.dart';
import 'package:jukebox/views/player/cover_colors.dart';

void main() {
  for (final brightness in Brightness.values) {
    test('a cover scheme recolours everything, ${brightness.name}', () {
      final base = buildAppTheme(const Color(0xFF0082C9), brightness);
      final cover = ColorScheme.fromSeed(
        seedColor: const Color(0xFFD0471F),
        brightness: brightness,
      );
      final themed = coverTheme(base, cover);

      expect(themed.brightness, brightness);
      expect(themed.colorScheme, cover);
      expect(themed.scaffoldBackgroundColor, cover.surface);
      expect(AppSurfaces.ofTheme(themed).accent, cover.primary);
      expect(themed.bottomSheetTheme.shape, base.bottomSheetTheme.shape);
    });
  }

  test('the app theme stands as it is while no cover scheme is known', () {
    final base = buildAppTheme(const Color(0xFF0082C9), Brightness.light);
    expect(identical(coverTheme(base, base.colorScheme), base), isTrue);
  });
}
