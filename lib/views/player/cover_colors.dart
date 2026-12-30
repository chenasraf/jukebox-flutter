import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/widgets/avif_image.dart';

import 'package:jukebox/downloads/download_manager.dart';
import 'package:jukebox/services/podcast_service.dart';
import 'package:jukebox/theme/app_theme.dart';
import 'package:jukebox/utils/cover_source.dart';
import 'package:jukebox/views/player/cover_swipe.dart';

/// The cover at [url] as an image provider: held in the address itself, read
/// from the copy kept with a download, or fetched (with the session's
/// sign-in for the server's own); null when there is no cover.
ImageProvider? coverImageProvider(String? url) {
  final inline = dataCoverBytes(url);
  if (inline != null) return MemoryImage(inline);
  final kept = DownloadManager.maybeInstance?.coverFile(url);
  if (kept != null) return AvifAwareFileImage(kept);
  final resolved = coverUrlOnServer(url);
  if (resolved == null || resolved.startsWith('data:')) return null;
  return AvifAwareNetworkImage(resolved, headers: coverHeaders(resolved));
}

/// Material colours drawn from a cover, so the player takes on the look of
/// what's playing. Until they're worked out, and for an episode without a
/// cover, the app's own colours stand in.
class CoverColors extends StatefulWidget {
  final String? coverUrl;
  final Widget Function(BuildContext context, ColorScheme scheme) builder;

  /// What stands in until the cover's colours are worked out; the app's own
  /// when null.
  final ColorScheme? fallback;

  const CoverColors({
    super.key,
    required this.coverUrl,
    required this.builder,
    this.fallback,
  });

  @override
  State<CoverColors> createState() => _CoverColorsState();
}

/// Starts working out the colours of the cover at [url], so they're at hand
/// by the time it is shown.
void warmCoverColors(BuildContext context, String? url) =>
    _CoverColorsState._ensure(Theme.of(context).brightness, url);

/// Remembers [scheme] as the colours of the cover at [url] in [brightness],
/// as if worked out from the image, for tests that have no image to read.
@visibleForTesting
void debugRememberCoverColors(
  String? url,
  Brightness brightness,
  ColorScheme scheme,
) =>
    _CoverColorsState._learn(_CoverColorsState._keyOf(brightness, url), scheme);

class _CoverColorsState extends State<CoverColors> {
  /// Schemes already worked out, by cover and brightness: working one out
  /// decodes the image and runs a quantizer over it, which is too slow to
  /// repeat on every open of Now Playing.
  static final Map<String, ColorScheme> _known = {};

  /// Ticks whenever a scheme is worked out, so every place showing that
  /// cover takes it up, not only the one that asked first.
  static final _learned = ValueNotifier<int>(0);

  static final Set<String> _working = {};
  static final Set<String> _unreadable = {};

  static String _keyOf(Brightness brightness, String? url) =>
      '${brightness.name}:$url';

  static void _learn(String key, ColorScheme scheme) {
    _known[key] = scheme;
    _learned.value++;
  }

  ColorScheme? _scheme;
  String? _for;

  @override
  void initState() {
    super.initState();
    _learned.addListener(_onLearned);
  }

  @override
  void dispose() {
    _learned.removeListener(_onLearned);
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolve();
  }

  @override
  void didUpdateWidget(CoverColors oldWidget) {
    super.didUpdateWidget(oldWidget);
    _resolve();
  }

  void _onLearned() {
    final known = _known[_for];
    if (mounted && known != null && !identical(known, _scheme)) {
      setState(() => _scheme = known);
    }
  }

  void _resolve() {
    final brightness = Theme.of(context).brightness;
    final key = _keyOf(brightness, widget.coverUrl);
    if (key != _for) {
      _for = key;
      _scheme = null;
    }
    final known = _known[key];
    if (known != null) {
      _scheme = known;
      return;
    }
    _ensure(brightness, widget.coverUrl);
  }

  static void _ensure(Brightness brightness, String? url) {
    final key = _keyOf(brightness, url);
    if (_known.containsKey(key)) return;
    if (_working.contains(key) || _unreadable.contains(key)) return;
    // Right after the app starts, the cover can't be read until the sign-in
    // is restored; asked again on the next rebuild, it can.
    final provider = coverImageProvider(url);
    if (provider == null) return;
    _working.add(key);
    ColorScheme.fromImageProvider(provider: provider, brightness: brightness)
        .then((scheme) => _learn(key, scheme))
        .catchError((Object _) {
          // An unreadable cover keeps the app's colours.
          _unreadable.add(key);
        })
        .whenComplete(() => _working.remove(key));
  }

  @override
  Widget build(BuildContext context) => widget.builder(
    context,
    _scheme ?? widget.fallback ?? Theme.of(context).colorScheme,
  );
}

/// [base] recoloured from [scheme]: every colour ThemeData works out from its
/// scheme — scaffold, canvas, indicator, the app's surface extension — is
/// worked out again, so nothing under it keeps the app's accent. Shapes and
/// type stay the app's.
ThemeData coverTheme(ThemeData base, ColorScheme scheme) {
  if (identical(scheme, base.colorScheme)) return base;
  final themed = ThemeData.from(
    colorScheme: scheme,
    textTheme: base.textTheme.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    ),
    useMaterial3: true,
  );
  return themed.copyWith(
    platform: base.platform,
    visualDensity: base.visualDensity,
    pageTransitionsTheme: base.pageTransitionsTheme,
    cardTheme: base.cardTheme,
    popupMenuTheme: base.popupMenuTheme,
    bottomSheetTheme: base.bottomSheetTheme,
    extensions: [
      ...base.extensions.values.where((e) => e is! AppSurfaces),
      AppSurfaces.fromScheme(scheme),
    ],
  );
}

/// Gives everything under it the colours of the cover at [coverUrl], the
/// app's own standing in until they're worked out. With [swipe], the colours
/// blend towards those of the cover being swiped in.
class CoverTheme extends StatelessWidget {
  final String? coverUrl;
  final CoverSwipe? swipe;
  final Widget child;

  const CoverTheme({
    super.key,
    required this.coverUrl,
    this.swipe,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => CoverColors(
    coverUrl: coverUrl,
    builder: (context, scheme) {
      final base = Theme.of(context);
      final swipe = this.swipe;
      if (swipe == null) {
        return Theme(data: coverTheme(base, scheme), child: child);
      }
      // The same widgets whether a swipe is on or not, so nothing under it
      // is built afresh as one starts.
      return ListenableBuilder(
        listenable: swipe,
        builder: (context, child) => CoverColors(
          coverUrl: swipe.toward?.cover ?? coverUrl,
          fallback: scheme,
          builder: (context, other) => Theme(
            data: coverTheme(
              base,
              swipe.t == 0 ? scheme : ColorScheme.lerp(scheme, other, swipe.t),
            ),
            child: child!,
          ),
        ),
        child: child,
      );
    },
  );
}
