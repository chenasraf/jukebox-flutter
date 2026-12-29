import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';

/// The home section: a welcome over an otherwise empty page.
class HomeSectionView extends StatelessWidget {
  final ScrollController scrollController;

  const HomeSectionView({super.key, required this.scrollController});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final padding = MediaQuery.paddingOf(context);
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        controller: scrollController,
        padding: EdgeInsetsDirectional.only(bottom: padding.bottom),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: (constraints.maxHeight - padding.bottom).clamp(
              0,
              double.infinity,
            ),
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.library_music_outlined,
                    size: 64,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    m.home.emptyTitle,
                    style: theme.textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    m.home.emptyBody,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
