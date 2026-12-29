import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';

import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/player_view_model.dart';
import 'package:jukebox/player/sleep_timer.dart';
import 'package:jukebox/views/player/player_scope.dart';
import 'package:jukebox/widgets/adaptive_panel.dart';

/// Builds from the player in scope, nothing when there is none or nothing is
/// queued. With [followPosition] it rebuilds as playback moves, which only
/// the parts showing the position should ask for.
class PlayerViewBuilder extends StatelessWidget {
  final bool followPosition;
  final Widget Function(
    BuildContext context,
    PlayerController player,
    PlayerViewModel view,
  )
  builder;

  const PlayerViewBuilder({
    super.key,
    this.followPosition = false,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    final player = PlayerScope.maybeOf(context);
    if (player == null || player.current == null) {
      return const SizedBox.shrink();
    }
    if (!followPosition) {
      return builder(
        context,
        player,
        PlayerViewModel.of(player, player.position.value),
      );
    }
    return ValueListenableBuilder<Duration>(
      valueListenable: player.position,
      builder: (context, position, _) =>
          builder(context, player, PlayerViewModel.of(player, position)),
    );
  }
}

/// The play/pause button, spinning while the stream opens or buffers.
class PlayPauseButton extends StatelessWidget {
  final PlayerController player;
  final PlayerViewModel view;
  final double size;
  final bool filled;
  final Color? color;
  final Color? foreground;

  const PlayPauseButton({
    super.key,
    required this.player,
    required this.view,
    this.size = 40,
    this.filled = false,
    this.color,
    this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fg = foreground ?? (filled ? cs.onPrimary : cs.onSurface);
    final icon = view.loading
        ? SizedBox(
            width: size * 0.5,
            height: size * 0.5,
            child: CircularProgressIndicator(strokeWidth: 2.5, color: fg),
          )
        : Icon(
            view.playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
            size: size * 0.6,
            color: fg,
          );
    final tooltip = view.playing ? m.player.pause : m.player.play;
    if (!filled) {
      return IconButton(
        tooltip: tooltip,
        iconSize: size * 0.6,
        onPressed: player.togglePlay,
        icon: icon,
      );
    }
    return Tooltip(
      message: tooltip,
      child: Material(
        color: color ?? cs.primary,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: player.togglePlay,
          child: SizedBox(
            width: size,
            height: size,
            child: Center(child: icon),
          ),
        ),
      ),
    );
  }
}

/// A skip back or forward button labelled with how far it jumps.
class SkipButton extends StatelessWidget {
  final bool forward;
  final int seconds;
  final VoidCallback onPressed;
  final double size;
  final Color? color;

  const SkipButton({
    super.key,
    required this.forward,
    required this.seconds,
    required this.onPressed,
    this.size = 32,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final fg = color ?? Theme.of(context).colorScheme.onSurface;
    return IconButton(
      tooltip: forward
          ? m.player.skipForward(seconds)
          : m.player.skipBack(seconds),
      onPressed: onPressed,
      icon: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // The arrows turn the way time runs, whatever the text direction.
            Directionality(
              textDirection: TextDirection.ltr,
              child: Icon(
                forward
                    ? Icons.rotate_right_rounded
                    : Icons.rotate_left_rounded,
                size: size,
                color: fg,
              ),
            ),
            Padding(
              padding: EdgeInsetsDirectional.only(top: size * 0.08),
              child: Text(
                '$seconds',
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontSize: size * 0.3,
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The seek bar with elapsed and remaining time under it, or either side of
/// it when [inline]. Dragging shows where the thumb is and seeks once let go.
class PlayerSeekBar extends StatefulWidget {
  final PlayerController player;
  final Color? color;
  final Color? labelColor;
  final bool inline;

  const PlayerSeekBar({
    super.key,
    required this.player,
    this.color,
    this.labelColor,
    this.inline = false,
  });

  @override
  State<PlayerSeekBar> createState() => _PlayerSeekBarState();
}

class _PlayerSeekBarState extends State<PlayerSeekBar> {
  double? _dragging;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ValueListenableBuilder<Duration>(
      valueListenable: widget.player.position,
      builder: (context, position, _) {
        final view = PlayerViewModel.of(widget.player, position);
        final total = view.duration;
        final shown = _dragging != null && total != null
            ? PlayerViewModel.of(widget.player, total * _dragging!)
            : view;
        final labelStyle = theme.textTheme.labelSmall?.copyWith(
          color: widget.labelColor ?? theme.colorScheme.onSurfaceVariant,
          fontFeatures: const [FontFeature.tabularFigures()],
        );
        final slider = SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 3,
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
            activeTrackColor: widget.color,
            thumbColor: widget.color,
            inactiveTrackColor: widget.color?.withValues(alpha: 0.25),
          ),
          child: Slider(
            value: _dragging ?? view.progress ?? 0,
            semanticFormatterCallback: (_) => shown.elapsedLabel,
            onChanged: total == null
                ? null
                : (v) => setState(() => _dragging = v),
            onChangeEnd: total == null
                ? null
                : (v) {
                    setState(() => _dragging = null);
                    widget.player.seek(total * v);
                  },
          ),
        );
        if (widget.inline) {
          return Row(
            children: [
              Text(shown.elapsedLabel, style: labelStyle),
              Expanded(child: slider),
              Text(shown.remainingLabel, style: labelStyle),
            ],
          );
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            slider,
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 24),
              child: Row(
                children: [
                  Text(shown.elapsedLabel, style: labelStyle),
                  const Spacer(),
                  Text(shown.remainingLabel, style: labelStyle),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Opens the speed choices from [anchor].
Future<void> showSpeedPicker(BuildContext anchor, PlayerController player) {
  return showAdaptivePanel<void>(
    anchor,
    popoverWidth: 220,
    builder: (context) => _InAnchorTheme(
      anchor: anchor,
      child: Builder(
        builder: (context) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _PanelTitle(m.player.speed),
            for (final speed in kPlaybackSpeeds)
              ListTile(
                dense: true,
                title: Text(formatSpeed(speed)),
                trailing: speed == player.speed
                    ? const Icon(Icons.check_rounded)
                    : null,
                selected: speed == player.speed,
                onTap: () {
                  player.setSpeed(speed);
                  Navigator.of(context).pop();
                },
              ),
          ],
        ),
      ),
    ),
  );
}

/// A panel opened from a player control keeps the player's cover colours,
/// which a sheet, built on the app's navigator, would otherwise lose.
class _InAnchorTheme extends StatelessWidget {
  final BuildContext anchor;
  final Widget child;

  const _InAnchorTheme({required this.anchor, required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(anchor);
    return Theme(
      data: theme,
      child: Material(type: MaterialType.transparency, child: child),
    );
  }
}

/// How long a sleep timer can be set for, in minutes.
const List<int> kSleepMinutes = [5, 10, 15, 30, 45, 60, 90];

/// Opens the sleep timer choices from [anchor].
Future<void> showSleepTimerPicker(
  BuildContext anchor,
  PlayerController player,
) {
  return showAdaptivePanel<void>(
    anchor,
    popoverWidth: 240,
    builder: (context) => _InAnchorTheme(
      anchor: anchor,
      child: Builder(
        builder: (context) {
          final timer = player.sleepTimer;
          void pick(VoidCallback choice) {
            choice();
            Navigator.of(context).pop();
          }

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _PanelTitle(m.player.sleepTimer),
              for (final minutes in kSleepMinutes)
                ListTile(
                  dense: true,
                  title: Text(m.player.sleepMinutes(minutes)),
                  onTap: () => pick(
                    () => player.setSleepTimer(Duration(minutes: minutes)),
                  ),
                ),
              ListTile(
                dense: true,
                title: Text(m.player.sleepEndOfEpisode),
                selected: timer.mode == SleepMode.endOfEpisode,
                trailing: timer.mode == SleepMode.endOfEpisode
                    ? const Icon(Icons.check_rounded)
                    : null,
                onTap: () => pick(player.sleepAtEndOfEpisode),
              ),
              if (timer.isActive)
                ListTile(
                  dense: true,
                  leading: const Icon(Icons.timer_off_outlined),
                  title: Text(m.player.sleepOff),
                  onTap: () => pick(player.cancelSleepTimer),
                ),
            ],
          );
        },
      ),
    ),
  );
}

class _PanelTitle extends StatelessWidget {
  final String text;

  const _PanelTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 4),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(text, style: Theme.of(context).textTheme.titleSmall),
      ),
    );
  }
}

/// The speed button, showing the speed set.
class SpeedButton extends StatelessWidget {
  final PlayerController player;
  final PlayerViewModel view;
  final Color? color;

  const SpeedButton({
    super.key,
    required this.player,
    required this.view,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (anchor) => TextButton(
        style: TextButton.styleFrom(foregroundColor: color),
        onPressed: () => showSpeedPicker(anchor, player),
        child: Semantics(
          label: m.player.speed,
          child: Text(
            view.speedLabel,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}

/// The sleep timer button, showing the time left while one runs.
class SleepTimerButton extends StatelessWidget {
  final PlayerController player;
  final PlayerViewModel view;
  final Color? color;

  const SleepTimerButton({
    super.key,
    required this.player,
    required this.view,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final label = view.sleepLabel;
    return Builder(
      builder: (anchor) => label == null
          ? IconButton(
              tooltip: m.player.sleepTimer,
              color: color,
              onPressed: () => showSleepTimerPicker(anchor, player),
              icon: const Icon(Icons.bedtime_outlined),
            )
          : TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: color),
              onPressed: () => showSleepTimerPicker(anchor, player),
              icon: const Icon(Icons.bedtime_rounded, size: 18),
              label: Text(
                label,
                style: const TextStyle(
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
    );
  }
}

/// Previous, skip back, play/pause, skip forward and next, in a row.
class TransportRow extends StatelessWidget {
  final PlayerController player;
  final PlayerViewModel view;
  final double playSize;
  final Color? color;
  final Color? accent;
  final Color? onAccent;

  const TransportRow({
    super.key,
    required this.player,
    required this.view,
    this.playSize = 64,
    this.color,
    this.accent,
    this.onAccent,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        IconButton(
          tooltip: m.player.previous,
          color: color,
          iconSize: 30,
          onPressed: view.canPrevious ? player.previous : null,
          icon: const Icon(Icons.skip_previous_rounded),
        ),
        SkipButton(
          forward: false,
          seconds: view.skips.back,
          onPressed: player.skipBack,
          color: color,
        ),
        PlayPauseButton(
          player: player,
          view: view,
          size: playSize,
          filled: true,
          color: accent,
          foreground: onAccent,
        ),
        SkipButton(
          forward: true,
          seconds: view.skips.forward,
          onPressed: player.skipForward,
          color: color,
        ),
        IconButton(
          tooltip: m.player.next,
          color: color,
          iconSize: 30,
          onPressed: view.canNext ? player.next : null,
          icon: const Icon(Icons.skip_next_rounded),
        ),
      ],
    );
  }
}
