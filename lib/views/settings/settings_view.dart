import 'package:material_ui/material_ui.dart';
import 'package:jukebox/theme/app_theme.dart';
import 'package:jukebox/utils/form_factor.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox/views/settings/diagnostic_logs_view.dart';
import 'package:jukebox/views/settings/general_settings_view.dart';
import 'package:jukebox/views/settings/notification_settings_view.dart';
import 'package:jukebox/views/settings/settings_search_view.dart';
import 'package:jukebox/views/settings/settings_tiles.dart';
import 'package:jukebox/widgets/search_field.dart';
import 'package:jukebox_core/utils/search_match.dart';

const double _sidebarWidth = 300;

enum _Section { general, notifications, diagnostics }

typedef _SectionEntry = ({
  _Section section,
  IconData icon,
  String title,
  String subtitle,
});

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  /// The section the sidebar shows beside itself. Nothing opens by itself on
  /// the narrow layout, where this is the section last opened and never read.
  var _section = _Section.general;

  List<_SectionEntry> get _sections => [
    (
      section: _Section.general,
      icon: Icons.tune,
      title: m.settings.generalSection,
      subtitle: m.settings.generalSectionBody,
    ),
    (
      section: _Section.notifications,
      icon: Icons.notifications_outlined,
      title: m.settings.notificationsSection,
      subtitle: m.settings.notificationsSectionBody,
    ),
    (
      section: _Section.diagnostics,
      icon: Icons.bug_report_outlined,
      title: m.settings.diagnostics.title,
      subtitle: m.settings.diagnostics.subtitle,
    ),
  ];

  Widget _page(_Section section, {required bool embedded}) => switch (section) {
    _Section.general => GeneralSettingsView(embedded: embedded),
    _Section.notifications => NotificationSettingsView(embedded: embedded),
    _Section.diagnostics => DiagnosticLogsView(embedded: embedded),
  };

  void _open(Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  /// What's typed in the search field; settings show as results while it
  /// holds anything.
  var _query = SearchQuery('');
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchCtrl.clear();
    setState(() => _query = SearchQuery(''));
  }

  /// Opens [section] from search: beside the sidebar on a wide window, where
  /// the search then gives way to it, or as a screen of its own.
  void _openSection(_Section section, {required bool wide}) {
    if (!wide) return _open(_page(section, embedded: false));
    _clearSearch();
    setState(() => _section = section);
  }

  Widget _results(List<_SectionEntry> sections, {required bool wide}) {
    final pages = <SettingsSearchPage>[
      for (final entry in sections)
        if (entry.section != _Section.diagnostics)
          (
            path: entry.title,
            build: (_) => _page(entry.section, embedded: true),
            open: () => _openSection(entry.section, wide: wide),
          ),
    ];
    final pageTiles = <Widget>[
      for (final entry in sections)
        if (_query.matches([entry.title, entry.subtitle]))
          SettingsPageTile(
            icon: entry.icon,
            title: entry.title,
            subtitle: entry.subtitle,
            onTap: () => _openSection(entry.section, wide: wide),
          ),
    ];
    return SettingsSearchResults(
      query: _query,
      pages: pages,
      pageTiles: pageTiles,
    );
  }

  Widget _searchField() => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 12, 4),
    child: SearchField(
      controller: _searchCtrl,
      hintText: m.settings.searchHint,
      onChanged: (query) => setState(() => _query = query),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final sections = _sections;
    final selected = sections.any((e) => e.section == _section)
        ? _section
        : sections.first.section;
    final searching = _query.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: Text(m.settings.title)),
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (!isWideWidth(constraints.maxWidth)) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _searchField(),
                Expanded(
                  child: searching
                      ? _results(sections, wide: false)
                      : SettingsList(
                          children: [
                            SettingsGroup(
                              children: [
                                for (final entry in sections)
                                  SettingsPageTile(
                                    icon: entry.icon,
                                    title: entry.title,
                                    subtitle: entry.subtitle,
                                    onTap: () => _open(
                                      _page(entry.section, embedded: false),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                ),
              ],
            );
          }
          return Row(
            children: [
              SizedBox(
                width: _sidebarWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _searchField(),
                    Expanded(
                      child: _Sidebar(
                        children: [
                          for (final entry in sections)
                            SettingsPageTile(
                              icon: entry.icon,
                              title: entry.title,
                              subtitle: entry.subtitle,
                              selected: !searching && entry.section == selected,
                              onTap: () =>
                                  _openSection(entry.section, wide: true),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const VerticalDivider(width: 1, thickness: 1),
              Expanded(
                child: searching
                    ? _results(sections, wide: true)
                    : _page(selected, embedded: true),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// The sections beside the open one on a wide window, drawn as a sidebar:
/// plain rows, the open one marked by a rounded highlight.
class _Sidebar extends StatelessWidget {
  final List<Widget> children;

  const _Sidebar({required this.children});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return ListTileTheme(
      data: theme.listTileTheme.copyWith(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SurfaceRadius.card),
        ),
        selectedColor: cs.onSecondaryContainer,
        selectedTileColor: cs.secondaryContainer,
        contentPadding: const EdgeInsetsDirectional.only(start: 12, end: 12),
        subtitleTextStyle: theme.textTheme.bodySmall?.copyWith(
          color: cs.onSurfaceVariant,
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 16),
        children: [
          for (final child in children)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: child,
            ),
        ],
      ),
    );
  }
}
