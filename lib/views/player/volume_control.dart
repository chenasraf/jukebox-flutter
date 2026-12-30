import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';

import 'package:jukebox/player/player_controller.dart';

/// The listener's volume on the player bar, as on the web: a button that
/// mutes, its icon following the level, with the slider standing up over it
/// while the pointer is on either. Scrolling over the button turns the
/// volume up or down.
class VolumeControl extends StatefulWidget {
  final PlayerController player;

  const VolumeControl({super.key, required this.player});

  @override
  State<VolumeControl> createState() => _VolumeControlState();
}

class _VolumeControlState extends State<VolumeControl> {
  final _portal = OverlayPortalController();
  final _link = LayerLink();
  Timer? _hide;

  @override
  void dispose() {
    _hide?.cancel();
    super.dispose();
  }

  void _enter(PointerEvent _) {
    _hide?.cancel();
    _portal.show();
  }

  // A moment's grace, so the pointer can cross from the button to the slider.
  void _exit(PointerEvent _) {
    _hide?.cancel();
    _hide = Timer(const Duration(milliseconds: 250), () {
      if (mounted) _portal.hide();
    });
  }

  void _scroll(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    final player = widget.player;
    final from = player.muted ? 0.0 : player.volume;
    player.setVolume(from - event.scrollDelta.dy / 1000);
  }

  @override
  Widget build(BuildContext context) {
    final player = widget.player;
    return ListenableBuilder(
      listenable: player,
      builder: (context, _) {
        final level = player.muted ? 0.0 : player.volume;
        final silent = level == 0;
        return CompositedTransformTarget(
          link: _link,
          child: OverlayPortal(
            controller: _portal,
            overlayChildBuilder: (context) => Align(
              alignment: AlignmentDirectional.topStart,
              child: CompositedTransformFollower(
                link: _link,
                targetAnchor: Alignment.topCenter,
                followerAnchor: Alignment.bottomCenter,
                child: MouseRegion(
                  onEnter: _enter,
                  onExit: _exit,
                  child: _VolumePopup(player: player),
                ),
              ),
            ),
            child: MouseRegion(
              onEnter: _enter,
              onExit: _exit,
              child: Listener(
                onPointerSignal: _scroll,
                child: IconButton(
                  key: const ValueKey('volume-button'),
                  tooltip: silent ? m.player.unmute : m.player.mute,
                  onPressed: player.toggleMute,
                  icon: Icon(switch (level) {
                    0.0 => Icons.volume_off_rounded,
                    < 0.34 => Icons.volume_mute_rounded,
                    < 0.67 => Icons.volume_down_rounded,
                    _ => Icons.volume_up_rounded,
                  }),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _VolumePopup extends StatelessWidget {
  final PlayerController player;

  const _VolumePopup({required this.player});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: player,
      builder: (context, _) {
        final level = player.muted ? 0.0 : player.volume;
        // The padding below bridges the gap to the button, so moving up to
        // the slider keeps the pointer over the control.
        return Padding(
          padding: const EdgeInsetsDirectional.only(bottom: 4),
          child: Material(
            key: const ValueKey('volume-popup'),
            color: cs.surfaceContainerHigh,
            elevation: 4,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(vertical: 8),
              child: SizedBox(
                width: 40,
                height: 132,
                child: RotatedBox(
                  quarterTurns: 3,
                  child: Slider(
                    key: const ValueKey('volume-slider'),
                    value: level,
                    semanticFormatterCallback: (v) => '${(v * 100).round()}%',
                    label: m.player.volume,
                    onChanged: player.setVolume,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
