import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/services/locale_service.dart';
import 'package:jukebox_core/services/prefs_service.dart';
import 'package:jukebox_core/services/theming_service.dart';
import 'package:jukebox_core/utils/platform_info.dart';
import 'package:jukebox/downloads/download_manager.dart';
import 'package:jukebox/views/settings/navigation_settings_view.dart';
import 'package:jukebox/views/settings/settings_tiles.dart';

class GeneralSettingsView extends StatefulWidget {
  /// Drawn beside the settings sidebar rather than as a screen of its own, so
  /// the row naming it is already on show and a bar repeating that name is
  /// chrome for nothing.
  final bool embedded;

  const GeneralSettingsView({super.key, this.embedded = false});

  @override
  State<GeneralSettingsView> createState() => _GeneralSettingsViewState();
}

class _GeneralSettingsViewState extends State<GeneralSettingsView> {
  late String? _selectedLocale;
  late String? _selectedTheme;

  @override
  void initState() {
    super.initState();
    _selectedLocale = PrefsService.instance.locale;
    _selectedTheme = PrefsService.instance.themeMode;
  }

  Future<void> _setLocale(String? value) async {
    await LocaleService.instance.setLocale(value);
    if (!mounted) return;
    setState(() => _selectedLocale = value);
  }

  String _localeLabel(String? code) =>
      languageNativeNames[code] ?? m.settings.systemLanguage;

  Future<void> _setTheme(String? value) async {
    await ThemingService.instance.setThemeMode(value);
    if (!mounted) return;
    setState(() => _selectedTheme = value);
  }

  String _themeLabel(String? code) => switch (code) {
    'light' => m.settings.themeNames.light,
    'dark' => m.settings.themeNames.dark,
    _ => m.settings.themeNames.system,
  };

  Future<void> _toggleUseServerThemeColor(bool value) async {
    await ThemingService.instance.setUseServerThemeColor(value);
  }

  Future<void> _setDownloadOverMobileData(bool value) async {
    await PrefsService.instance.setDownloadOverMobileData(value);
    await DownloadManager.maybeInstance?.mobileDataChanged();
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PrefsService>();

    return settingsScaffold(
      context,
      appBar: widget.embedded
          ? null
          : AppBar(title: Text(m.settings.generalSection)),
      body: SettingsList(
        children: [
          SettingsGroup(
            children: [
              ChoiceSettingTile<String?>(
                icon: Icons.language,
                title: m.settings.language,
                value: _selectedLocale,
                options: [
                  null,
                  for (final locale in supportedLocales) locale.languageCode,
                ],
                labelOf: _localeLabel,
                onChanged: _setLocale,
              ),
              ChoiceSettingTile<String?>(
                icon: Icons.palette_outlined,
                title: m.settings.theme,
                value: _selectedTheme,
                options: const [null, 'light', 'dark'],
                labelOf: _themeLabel,
                onChanged: _setTheme,
              ),
              SwitchSettingTile(
                icon: Icons.color_lens_outlined,
                title: m.settings.useServerThemeColor,
                subtitle: m.settings.useServerThemeColorBody,
                value: prefs.useServerThemeColor,
                onChanged: _toggleUseServerThemeColor,
              ),
            ],
          ),
          SettingsGroup(
            children: [
              SettingsPageTile(
                icon: Icons.view_carousel_outlined,
                title: m.settings.navigation,
                subtitle: m.settings.navigationBody,
                onTap: () => openNavigationSettings(context),
              ),
            ],
          ),
          // A desktop's network is never metered as far as the app can tell.
          if (PlatformInfo.isMobile && DownloadManager.maybeInstance != null)
            SettingsGroup(
              children: [
                SwitchSettingTile(
                  icon: Icons.signal_cellular_alt_rounded,
                  title: m.downloads.overMobileData,
                  subtitle: m.downloads.overMobileDataBody,
                  value: prefs.downloadOverMobileData,
                  onChanged: _setDownloadOverMobileData,
                ),
              ],
            ),
        ],
      ),
    );
  }
}
