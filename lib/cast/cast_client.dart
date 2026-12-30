/// A Cast receiver on the network: a TV, a speaker, a Chromecast.
class CastDevice {
  final String id;
  final String name;
  final String? model;

  const CastDevice({required this.id, required this.name, this.model});

  @override
  bool operator ==(Object other) => other is CastDevice && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

enum CastConnection { disconnected, connecting, connected }

/// What the receiver's player is doing with the media it was given.
enum CastPlayerState { idle, loading, buffering, playing, paused }

/// Why the receiver's player went idle.
enum CastIdleReason { none, finished, cancelled, interrupted, error }

class CastMediaStatus {
  final CastPlayerState state;
  final CastIdleReason idleReason;

  /// The id the media was loaded with, to tell its status from the last
  /// one's.
  final String? contentId;
  final Duration? duration;

  const CastMediaStatus({
    required this.state,
    this.idleReason = CastIdleReason.none,
    this.contentId,
    this.duration,
  });
}

/// Something to play on the receiver, with what it shows while it plays.
class CastMedia {
  final Uri url;
  final String contentType;
  final String title;
  final String? subtitle;
  final Uri? image;
  final Duration? duration;

  /// A broadcast, which the receiver plays live, with no length or seeking.
  final bool live;

  const CastMedia({
    required this.url,
    required this.contentType,
    required this.title,
    this.subtitle,
    this.image,
    this.duration,
    this.live = false,
  });

  /// Whether it is a video, which the receiver shows as a film rather than
  /// as music.
  bool get video => contentType.startsWith('video/');

  /// The receiver reports media by the id it was loaded with; the link is
  /// fresh for every load, so it tells one load from another.
  String get contentId => url.toString();
}

/// The Cast sender, reduced to what the app asks of it, so the cast session
/// can be driven by a fake in tests.
abstract class CastClient {
  /// Whether this build and platform can cast at all.
  bool get supported;

  /// Sets up the Cast framework for the Default Media Receiver and starts
  /// looking for devices. Safe to call again.
  Future<void> start();

  List<CastDevice> get devices;
  Stream<List<CastDevice>> get devicesStream;

  CastConnection get connection;
  Stream<CastConnection> get connectionStream;

  /// The device the session is with, while there is one.
  CastDevice? get connectedDevice;

  CastMediaStatus? get mediaStatus;
  Stream<CastMediaStatus?> get mediaStatusStream;
  Stream<Duration> get positionStream;

  /// Asks for a session with [device]. False when it couldn't be asked; the
  /// outcome arrives on [connectionStream].
  Future<bool> connect(CastDevice device);

  /// Ends the session and stops the receiver.
  Future<void> disconnect();

  Future<void> load(
    CastMedia media, {
    Duration start = Duration.zero,
    bool autoplay = false,
    double rate = 1,
  });
  Future<void> play();
  Future<void> pause();

  /// Moves to [position], leaving the receiver playing or paused as it was.
  Future<void> seek(Duration position);
  Future<void> setRate(double rate);
  Future<void> stop();
}
