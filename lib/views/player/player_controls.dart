import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';

import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/player_view_model.dart';
import 'package:jukebox/player/sleep_timer.dart';
import 'package:jukebox/utils/podcast_format.dart';
import 'package:jukebox/views/player/live_indicator.dart';
import 'package:jukebox/views/player/player_scope.dart';
import 'package:jukebox/views/player/player_sheet.dart';
import 'package:jukebox/widgets/adaptive_panel.dart';

/// Thickness of the seek bar's track.
const double kSeekTrackHeight = 3;

/// How far the seek bar's track stops short of each end of the slider, the
/// room its thumb's touch ring takes.
const double kSeekTrackInset = 14;

/// Where the track runs in a seek bar's slider laid out as [slider].
Rect seekTrackIn(Rect slider) => Rect.fromLTWH(
  slider.left + kSeekTrackInset,
  slider.center.dy - kSeekTrackHeight / 2,
  slider.width - 2 * kSeekTrackInset,
  kSeekTrackHeight,
);

/// A thin line of how far playback is, along the foot of the mini player and
/// the compact bar. A broadcast has nothing to show there.
class PlayerProgressLine extends StatelessWidget {
  final Color color;

  const PlayerProgressLine({super.key, required this.color});

  @override
  Widget build(BuildContext context) {
    return PlayerViewBuilder(
      followPosition: true,
      builder: (context, _, view) => view.live
          ? const SizedBox(height: 2)
          : ClipRRect(
              borderRadius: BorderRadius.circular(1),
              child: LinearProgressIndicator(
                value: view.progress ?? 0,
                minHeight: 2,
                color: color,
                backgroundColor: color.withValues(alpha: 0.2),
              ),
            ),
    );
  }
}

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

  /// The spots its slider and times register in, for a travelling copy.
  final GlideSpots Function(PlayerSheetAnchors anchors)? spots;

  const PlayerSeekBar({
    super.key,
    required this.player,
    this.color,
    this.labelColor,
    this.inline = false,
    this.spots,
  });

  /// The seek bar's time labels.
  static TextStyle? labelStyle(ThemeData theme, {Color? color}) =>
      theme.textTheme.labelSmall?.copyWith(
        color: color ?? theme.colorScheme.onSurfaceVariant,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  @override
  State<PlayerSeekBar> createState() => _PlayerSeekBarState();
}

class _PlayerSeekBarState extends State<PlayerSeekBar> {
  double? _dragging;

  @override
  Widget build(BuildContext context) {
    if (widget.player.isLive) return LiveSeekBar(inline: widget.inline);
    final theme = Theme.of(context);
    final glide = PlayerGlideScope.maybeOf(context);
    final spots = glide == null ? null : widget.spots?.call(glide.anchors);
    final bar = ValueListenableBuilder<Duration>(
      valueListenable: widget.player.position,
      builder: (context, position, _) {
        final view = PlayerViewModel.of(widget.player, position);
        final total = view.barLength;
        final start = view.barStart;
        Duration target(double v) => start + total! * v;
        // Short of the very end while dragging, which is where the next
        // chapter begins.
        final dragged = _dragging != null && total != null
            ? target(_dragging!) -
                  (_dragging! >= 1 && view.coversChapter
                      ? const Duration(milliseconds: 1)
                      : Duration.zero)
            : null;
        final shown = dragged != null
            ? PlayerViewModel.of(widget.player, dragged)
            : view;
        final labelStyle = PlayerSeekBar.labelStyle(
          theme,
          color: widget.labelColor,
        );
        final player = widget.player;
        // In an item with chapters a tap on the times switches the bar between
        // the chapter and the whole item.
        Widget times(Widget child) {
          if (view.chapter == null) return child;
          final whole = view.wholeItem;
          return Semantics(
            button: true,
            label: whole
                ? m.audiobooks.showChapterTime
                : m.audiobooks.showBookTime,
            child: GestureDetector(
              key: const ValueKey('seek-scope-toggle'),
              behavior: HitTestBehavior.opaque,
              onTap: () => player.setSeekWholeItem(!whole),
              child: child,
            ),
          );
        }

        final slider = SliderTheme(
          key: spots?.progress,
          data: SliderTheme.of(context).copyWith(
            trackHeight: kSeekTrackHeight,
            overlayShape: const RoundSliderOverlayShape(
              overlayRadius: kSeekTrackInset,
            ),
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
                    widget.player.seek(target(v));
                  },
          ),
        );
        if (widget.inline) {
          return Row(
            children: [
              times(Text(shown.elapsedLabel, style: labelStyle)),
              Expanded(child: slider),
              times(Text(shown.remainingLabel, style: labelStyle)),
            ],
          );
        }
        final wholeLeft = view.wholeRemaining;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            slider,
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 24),
              child: times(
                Row(
                  children: [
                    Text(
                      key: spots?.elapsed,
                      shown.elapsedLabel,
                      style: labelStyle,
                    ),
                    const Spacer(),
                    Text(
                      key: spots?.remaining,
                      shown.remainingLabel,
                      style: labelStyle,
                    ),
                  ],
                ),
              ),
            ),
            if (view.chapter != null && wholeLeft != null)
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 0),
                child: times(
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (view.coversChapter)
                        ClipRRect(
                          key: const ValueKey('whole-item-bar'),
                          borderRadius: BorderRadius.circular(1),
                          child: LinearProgressIndicator(
                            value: view.wholeProgress ?? 0,
                            minHeight: 2,
                            color: widget.color,
                            backgroundColor: (widget.color ?? labelStyle?.color)
                                ?.withValues(alpha: 0.2),
                          ),
                        ),
                      const SizedBox(height: 4),
                      Text(
                        m.audiobooks.leftInBook(
                          formatListeningTime(wholeLeft.inSeconds),
                        ),
                        style: labelStyle,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
    if (spots == null) return bar;
    return PlayerSheetGlideTarget(child: bar);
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
              if (player.chapters.isNotEmpty)
                ListTile(
                  dense: true,
                  title: Text(m.player.sleepEndOfChapter),
                  selected: timer.mode == SleepMode.endOfChapter,
                  trailing: timer.mode == SleepMode.endOfChapter
                      ? const Icon(Icons.check_rounded)
                      : null,
                  onTap: () => pick(player.sleepAtEndOfChapter),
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

/// Turns shuffle on and off, lit while it is on.
class ShuffleButton extends StatelessWidget {
  final PlayerController player;
  final PlayerViewModel view;
  final Color? color;

  const ShuffleButton({
    super.key,
    required this.player,
    required this.view,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final on = view.shuffle;
    return IconButton(
      key: const ValueKey('shuffle-toggle'),
      tooltip: on ? m.player.shuffleOn : m.player.shuffle,
      isSelected: on,
      color: on ? null : color,
      onPressed: () => player.setShuffle(!on),
      icon: const Icon(Icons.shuffle_rounded),
    );
  }
}

/// Turns repeat on and off, lit while it is on.
class RepeatButton extends StatelessWidget {
  final PlayerController player;
  final PlayerViewModel view;
  final Color? color;

  const RepeatButton({
    super.key,
    required this.player,
    required this.view,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final on = view.repeat;
    return IconButton(
      key: const ValueKey('repeat-toggle'),
      tooltip: on ? m.player.repeatOn : m.player.repeat,
      isSelected: on,
      color: on ? null : color,
      onPressed: () => player.setRepeat(!on),
      icon: const Icon(Icons.repeat_rounded),
    );
  }
}

/// Previous, skip back, play/pause, skip forward and next, in a row; the
/// skips only for an item that has them.
class TransportRow extends StatelessWidget {
  final PlayerController player;
  final PlayerViewModel view;
  final double playSize;
  final Color? color;
  final Color? accent;
  final Color? onAccent;

  /// The spots its buttons register in, for travelling copies.
  final GlideSpots Function(PlayerSheetAnchors anchors)? spots;

  const TransportRow({
    super.key,
    required this.player,
    required this.view,
    this.playSize = 64,
    this.color,
    this.accent,
    this.onAccent,
    this.spots,
  });

  @override
  Widget build(BuildContext context) {
    final spots = this.spots;
    final skips = view.skips;
    // Only play/pause travels from the mini player; the rest have no spot
    // there and fade in with the player around them.
    Widget spot(
      GlobalKey Function(GlideSpots s) key,
      Widget child, {
      bool sheetGlides = false,
    }) => spots == null
        ? child
        : PlayerSheetGlideTarget(
            anchor: (a) => key(spots(a)),
            sheetGlides: sheetGlides,
            child: child,
          );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        spot(
          (s) => s.previous,
          IconButton(
            tooltip: m.player.previous,
            color: color,
            iconSize: 30,
            onPressed: view.canPrevious ? player.previous : null,
            icon: const Icon(Icons.skip_previous_rounded),
          ),
        ),
        if (skips != null)
          spot(
            (s) => s.skipBack,
            SkipButton(
              forward: false,
              seconds: skips.back,
              onPressed: player.skipBack,
              color: color,
            ),
          ),
        spot(
          (s) => s.play,
          sheetGlides: true,
          PlayPauseButton(
            player: player,
            view: view,
            size: playSize,
            filled: true,
            color: accent,
            foreground: onAccent,
          ),
        ),
        if (skips != null)
          spot(
            (s) => s.skipForward,
            SkipButton(
              forward: true,
              seconds: skips.forward,
              onPressed: player.skipForward,
              color: color,
            ),
          ),
        spot(
          (s) => s.next,
          IconButton(
            tooltip: m.player.next,
            color: color,
            iconSize: 30,
            onPressed: view.canNext ? player.next : null,
            icon: const Icon(Icons.skip_next_rounded),
          ),
        ),
      ],
    );
  }
}
