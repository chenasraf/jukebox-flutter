import 'package:jukebox/player/playable.dart';

enum PlayerEventKind { started, paused, seeked, completed }

/// Something the listener did or the player reached, with where in the item
/// it happened, for anything that reports listening elsewhere.
class PlayerEvent {
  final PlayerEventKind kind;
  final Playable item;

  /// Into the whole item.
  final Duration position;

  /// The file [position] falls in, and where within that file, for kinds
  /// that file progress by file.
  final int file;
  final Duration filePosition;

  const PlayerEvent(
    this.kind,
    this.item,
    this.position, {
    this.file = 0,
    Duration? filePosition,
  }) : filePosition = filePosition ?? position;

  @override
  String toString() => 'PlayerEvent(${kind.name}, ${item.key}, $position)';
}
