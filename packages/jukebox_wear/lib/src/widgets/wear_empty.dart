import 'package:material_ui/material_ui.dart';
import 'package:jukebox_core/utils/text_direction.dart';

import 'wear_metrics.dart';

/// What a page says where its content would have been.
///
/// Held to the band rather than the full width: prose following the bezel is
/// shaved on every line but the widest.
class WearEmpty extends StatelessWidget {
  final String message;

  final double fontSize;

  const WearEmpty({super.key, required this.message, this.fontSize = 12});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: WearMetrics.bandInsets(context),
      child: Text(
        message,
        textAlign: TextAlign.center,
        textDirection: detectTextDirection(message),
        style: TextStyle(
          fontSize: fontSize,
          height: 1.3,
          color: Colors.white38,
        ),
      ),
    ),
  );
}
