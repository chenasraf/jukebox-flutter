import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

import 'package:jukebox_core/services/diagnostic_log.dart';

import 'package:jukebox/player/youtube_engine.dart';

/// Where the page that hosts YouTube's player says it comes from. YouTube's
/// embedded player wants to know which app embeds it, and asks apps in a
/// web view to name themselves by their app id this way; it is the page's
/// origin and the referrer its frame is loaded with.
const kYouTubeEmbedOrigin = 'https://dev.casraf.jukebox';

/// The page hosting YouTube's official player through its IFrame Player API,
/// with YouTube's own controls, in the system web view (`webview_flutter`):
/// Android's WebView, WKWebView on iOS and macOS.
///
/// It reports the player's state and, while a video plays, where it is,
/// four times a second, to the app over a JavaScript channel.
class WebYouTubeBridge implements YouTubeBridge {
  WebYouTubeBridge() {
    final params = WebViewPlatform.instance is WebKitWebViewPlatform
        ? WebKitWebViewControllerCreationParams(
            allowsInlineMediaPlayback: true,
            mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{},
          )
        : const PlatformWebViewControllerCreationParams();
    _controller = WebViewController.fromPlatformCreationParams(params);
    _setup = _setUp();
  }

  late final WebViewController _controller;
  late final Future<void> _setup;
  final _signals = StreamController<YouTubeSignal>.broadcast();
  bool _loaded = false;
  final _ready = Completer<void>();

  Future<void> _setUp() async {
    final platform = _controller.platform;
    if (platform is AndroidWebViewController) {
      // Playing is what the viewer asked for from the app's own controls,
      // which the page can't see as a gesture of its own.
      await platform.setMediaPlaybackRequiresUserGesture(false);
    }
    await _controller.setJavaScriptMode(JavaScriptMode.unrestricted);
    try {
      await _controller.setBackgroundColor(Colors.black);
    } catch (_) {
      // macOS's web view has no background colour of its own to set.
    }
    await _controller.addJavaScriptChannel(
      'Jukebox',
      onMessageReceived: (message) {
        YouTubeSignal? signal;
        try {
          signal = YouTubeSignal.fromJson(jsonDecode(message.message));
        } on FormatException {
          signal = null;
        }
        if (signal == null) return;
        if (signal.kind == YouTubeSignalKind.ready && !_ready.isCompleted) {
          _ready.complete();
        }
        if (!_signals.isClosed) _signals.add(signal);
      },
    );
    await _controller.setNavigationDelegate(
      NavigationDelegate(onNavigationRequest: _onNavigation),
    );
  }

  /// The player's own frames load inside the page; a link the viewer
  /// follows out of it (the title, "Watch on YouTube") opens in the browser
  /// rather than in place of the player.
  NavigationDecision _onNavigation(NavigationRequest request) {
    final url = request.url;
    if (!request.isMainFrame ||
        url.startsWith(kYouTubeEmbedOrigin) ||
        url.startsWith('about:')) {
      return NavigationDecision.navigate;
    }
    final uri = Uri.tryParse(url);
    if (uri != null && (uri.isScheme('https') || uri.isScheme('http'))) {
      unawaited(
        launchUrl(uri, mode: LaunchMode.externalApplication).catchError((
          Object e,
        ) {
          DiagnosticLog.instance.info('youtube', 'Link not opened: $e');
          return false;
        }),
      );
    }
    return NavigationDecision.prevent;
  }

  @override
  Stream<YouTubeSignal> get signals => _signals.stream;

  @override
  Future<void> open(
    String videoId, {
    required Duration start,
    bool play = false,
  }) async {
    final seconds = start.inSeconds;
    await _setup;
    if (!_loaded) {
      _loaded = true;
      await _controller.loadHtmlString(
        youTubePage(videoId: videoId, start: seconds, autoplay: play),
        baseUrl: '$kYouTubeEmbedOrigin/',
      );
      return;
    }
    await _run(
      'jukeboxOpen(${jsonEncode(videoId)}, $seconds, ${play ? 'true' : 'false'})',
    );
  }

  Future<void> _run(String script) async {
    await _ready.future;
    try {
      await _controller.runJavaScript(script);
    } catch (e) {
      DiagnosticLog.instance.info('youtube', 'Player call failed: $e');
    }
  }

  @override
  Future<void> play() => _run('player.playVideo()');

  @override
  Future<void> pause() => _run('player.pauseVideo()');

  @override
  Future<void> seek(Duration to) =>
      _run('player.seekTo(${to.inMilliseconds / 1000}, true)');

  @override
  Future<void> setVolume(double volume) =>
      _run('player.setVolume(${(volume.clamp(0.0, 1.0) * 100).round()})');

  @override
  Widget build(BuildContext context) => WebViewWidget(controller: _controller);

  @override
  Future<void> dispose() async {
    await _signals.close();
    try {
      await _controller.loadRequest(Uri.parse('about:blank'));
    } catch (_) {}
  }
}

/// The page that hosts YouTube's player: the IFrame Player API on
/// youtube-nocookie.com, as the web app embeds it, filling the page, with
/// YouTube's own controls. Its fullscreen button is left out, since the
/// app's own fullscreen shows the whole page.
String youTubePage({
  required String videoId,
  required int start,
  required bool autoplay,
}) =>
    '''
<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1">
<meta name="referrer" content="strict-origin-when-cross-origin">
<style>
html, body { margin: 0; height: 100%; background: #000; overflow: hidden; }
#player { position: absolute; top: 0; left: 0; width: 100%; height: 100%; border: 0; }
</style>
</head>
<body>
<div id="player"></div>
<script>
var player = null;
var ticker = null;
function post(message) { Jukebox.postMessage(JSON.stringify(message)); }
function withTime(message) {
  if (player && player.getCurrentTime) {
    message.time = player.getCurrentTime() || 0;
    message.duration = player.getDuration() || 0;
    message.loaded = player.getVideoLoadedFraction ? player.getVideoLoadedFraction() : 0;
  }
  return message;
}
function tick() { post(withTime({ event: 'time' })); }
function onYouTubeIframeAPIReady() {
  player = new YT.Player('player', {
    host: 'https://www.youtube-nocookie.com',
    videoId: ${jsonEncode(videoId)},
    width: '100%',
    height: '100%',
    playerVars: {
      autoplay: ${autoplay ? 1 : 0},
      playsinline: 1,
      rel: 0,
      fs: 0,
      start: $start,
      origin: ${jsonEncode(kYouTubeEmbedOrigin)}
    },
    events: {
      onReady: function () { post(withTime({ event: 'ready' })); },
      onStateChange: function (event) {
        clearInterval(ticker);
        if (event.data === 1) ticker = setInterval(tick, 250);
        post(withTime({ event: 'state', state: event.data }));
      },
      onError: function (event) { post({ event: 'error', code: event.data }); }
    }
  });
}
function jukeboxOpen(videoId, start, play) {
  if (!player || !player.loadVideoById) return;
  var options = { videoId: videoId, startSeconds: start };
  if (play) player.loadVideoById(options); else player.cueVideoById(options);
}
</script>
<script src="https://www.youtube.com/iframe_api"></script>
</body>
</html>
''';
