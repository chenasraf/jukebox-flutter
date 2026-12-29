import 'package:material_ui/material_ui.dart';
import 'package:jukebox_core/i18n.dart';

import '../widgets/wear_empty.dart';

/// The page the watch opens on.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.library_music_outlined,
          size: 28,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 8),
        WearEmpty(message: m.wear.homeEmpty),
      ],
    ),
  );
}
