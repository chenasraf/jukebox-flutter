import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/services/prefs_service.dart';

import 'package:jukebox/views/home/nav_section_meta.dart';
import 'package:jukebox/widgets/readable_width.dart';

/// Which sections the navigation shows, and in what order. Per device.
class NavigationSettingsView extends StatelessWidget {
  const NavigationSettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PrefsService>();
    final order = prefs.navOrder;
    final enabledCount = prefs.enabledNavOrder.length;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(m.settings.navigation)),
      body: ReadableWidth(
        child: ReorderableListView.builder(
          padding: const EdgeInsets.only(top: 8, bottom: 24),
          header: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 12),
            child: Text(
              m.settings.navigationHint,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          buildDefaultDragHandles: false,
          itemCount: order.length,
          onReorderItem: (from, to) {
            final next = List.of(order);
            next.insert(to, next.removeAt(from));
            PrefsService.instance.setNavOrder(next);
          },
          itemBuilder: (context, i) {
            final section = order[i];
            final shown = prefs.isNavSectionEnabled(section);
            final isLast = shown && enabledCount <= 1;
            return ListTile(
              key: ValueKey(section.id),
              leading: ReorderableDragStartListener(
                index: i,
                child: const Icon(Icons.drag_handle),
              ),
              title: Row(
                children: [
                  Icon(navSectionIcon(section), size: 20),
                  const SizedBox(width: 12),
                  Expanded(child: Text(navSectionTitle(section))),
                ],
              ),
              subtitle: isLast ? Text(m.settings.navigationLastSection) : null,
              trailing: Switch(
                value: shown,
                onChanged: isLast
                    ? null
                    : (on) => PrefsService.instance.setNavSectionEnabled(
                        section,
                        on,
                      ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Opens [NavigationSettingsView] over the current screen.
void openNavigationSettings(BuildContext context) => Navigator.of(
  context,
).push(MaterialPageRoute(builder: (_) => const NavigationSettingsView()));
