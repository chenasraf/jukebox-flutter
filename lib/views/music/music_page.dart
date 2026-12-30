import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';

import 'package:jukebox/utils/app_toast.dart';
import 'package:jukebox/views/music/music_controller.dart';
import 'package:jukebox/widgets/readable_width.dart';

/// The frame an album's, an artist's and a genre's page share: an app bar
/// over a scrolling header and content, read from the cache at once and from
/// the server after, with pull to refresh.
class MusicPage<T> extends StatefulWidget {
  final String title;
  final MusicLoader<T> loader;
  final String failedMessage;

  /// The slivers above the content, shown even before it has loaded.
  final List<Widget> Function(BuildContext context, T? value, PageLayout layout)
  header;

  /// The slivers of [value], once there is one.
  final List<Widget> Function(BuildContext context, T value, PageLayout layout)
  content;

  const MusicPage({
    super.key,
    required this.title,
    required this.loader,
    required this.failedMessage,
    required this.header,
    required this.content,
  });

  @override
  State<MusicPage<T>> createState() => _MusicPageState<T>();
}

/// How wide a page is laid out: [gutter] keeps rows readable on a wide window.
typedef PageLayout = ({bool wide, double gutter});

class _MusicPageState<T> extends State<MusicPage<T>> {
  MusicLoader<T> get _loader => widget.loader;

  @override
  void initState() {
    super.initState();
    _loader.addListener(_onChanged);
    _loader.load();
  }

  @override
  void dispose() {
    _loader.removeListener(_onChanged);
    _loader.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _pullToRefresh() async {
    await _loader.refresh();
    if (_loader.failed) {
      showAppToast(message: widget.failedMessage, kind: ToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final value = _loader.value;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final PageLayout layout = (
            wide: constraints.maxWidth >= 600,
            gutter: math.max(0.0, (constraints.maxWidth - kReadableWidth) / 2),
          );
          return RefreshIndicator(
            onRefresh: _pullToRefresh,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                ...widget.header(context, value, layout),
                if (value == null)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: _loader.failed
                          ? Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(widget.failedMessage),
                                const SizedBox(height: 8),
                                TextButton(
                                  onPressed: _loader.refresh,
                                  child: Text(m.common.retry),
                                ),
                              ],
                            )
                          : const CircularProgressIndicator(),
                    ),
                  )
                else
                  ...widget.content(context, value, layout),
                SliverPadding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.paddingOf(context).bottom + 16,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// A page's header: a large cover beside its lines on a wide window, above
/// them, centred, on a narrow one.
class MusicPageHeader extends StatelessWidget {
  final Widget cover;
  final String title;
  final List<Widget> lines;
  final bool wide;

  const MusicPageHeader({
    super.key,
    required this.cover,
    required this.title,
    required this.lines,
    required this.wide,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final meta = Column(
      crossAxisAlignment: wide
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Text(
          title,
          style: theme.textTheme.headlineSmall,
          textAlign: wide ? TextAlign.start : TextAlign.center,
        ),
        for (final line in lines)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 4),
            child: line,
          ),
      ],
    );
    final sized = SizedBox(width: wide ? 200 : 180, child: cover);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 8),
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                sized,
                const SizedBox(width: 24),
                Expanded(child: meta),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(child: sized),
                const SizedBox(height: 16),
                meta,
              ],
            ),
    );
  }
}

/// A muted line of a [MusicPageHeader].
class HeaderLine extends StatelessWidget {
  final String text;
  final bool wide;
  final TextStyle? style;

  const HeaderLine(this.text, {super.key, required this.wide, this.style});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      textAlign: wide ? TextAlign.start : TextAlign.center,
      style: (style ?? theme.textTheme.bodyMedium)?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

/// A sliver padded to a page's readable width.
Widget readable(PageLayout layout, Widget sliver) => SliverPadding(
  padding: EdgeInsetsDirectional.symmetric(horizontal: layout.gutter),
  sliver: sliver,
);
