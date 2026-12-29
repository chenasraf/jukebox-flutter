import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Requests to open the app somewhere, arriving from outside it as a
/// `jukebox://` VIEW intent.
///
/// The two arrivals take different routes because they happen at different
/// moments, and each takes the cheapest one for its moment:
///
/// * **A cold launch** carries the link in the Dart entrypoint arguments,
///   beside the screen shape and for the same reason — the first channel round
///   trip lands 311 ms after the first frame, and a launch that draws the wrong
///   page for a third of a second before correcting itself is visible. Read
///   before `runApp`, the destination is the first thing drawn.
/// * **An intent reaching an app already running** cannot use entrypoint
///   arguments at all — the engine is up — so it arrives on an event channel
///   from `onNewIntent`.
///
/// Both are normalised to a `jukebox://` URL in the activity, so this side
/// knows one grammar however the intent carried it.
class WearDeepLink extends ChangeNotifier {
  WearDeepLink._();

  static final WearDeepLink instance = WearDeepLink._();

  static const scheme = 'jukebox';

  static const _channel = EventChannel('dev.casraf.jukebox/deep_link');

  @visibleForTesting
  static EventChannel get channel => _channel;

  Uri? _pending;

  /// The request waiting to be applied, or null. Cleared by [take].
  Uri? get pending => _pending;

  StreamSubscription<dynamic>? _subscription;

  /// The launch link, out of the arguments the activity passed the entrypoint.
  ///
  /// Scans rather than indexes: the shape argument rides the same list, and
  /// two readers agreeing on a position is a coupling that breaks silently the
  /// first time one of them stops being passed.
  void markFrom(List<String> args) {
    for (final arg in args) {
      final link = parse(arg);
      if (link != null) {
        _pending = link;
        return;
      }
    }
  }

  /// Listen for links arriving while the app is already up. Never cancelled —
  /// the singleton lives as long as the process, and a cancel would drop the
  /// activity's sink for anything else reading it.
  Future<void> start() async {
    if (_subscription != null) return;
    try {
      _subscription = _channel.receiveBroadcastStream().listen((event) {
        final link = parse(event as String?);
        if (link == null) return;
        _pending = link;
        notifyListeners();
      }, onError: (_) {});
    } on MissingPluginException catch (_) {}
  }

  /// The pending request, cleared. A request is acted on once: re-applying it
  /// on the next rebuild would drag the wearer back to it every time they
  /// moved somewhere else by hand.
  Uri? take() {
    final link = _pending;
    _pending = null;
    return link;
  }

  /// [url] as one of this app's links, or null when it is not one.
  static Uri? parse(String? url) {
    if (url == null || url.isEmpty) return null;
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != scheme || uri.host.isEmpty) return null;
    return uri;
  }
}
