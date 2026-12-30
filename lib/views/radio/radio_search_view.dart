import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/radio.dart';
import 'package:jukebox_core/services/diagnostic_log.dart';
import 'package:jukebox_core/utils/text_direction.dart';

import 'package:jukebox/utils/app_toast.dart';
import 'package:jukebox/views/music/music_widgets.dart';
import 'package:jukebox/views/radio/radio_controller.dart';
import 'package:jukebox/views/radio/radio_widgets.dart';
import 'package:jukebox/widgets/readable_width.dart';

/// Searches Radio Browser by station name, through the server, and saves the
/// stations picked from the results.
class RadioSearchView extends StatefulWidget {
  final RadioController controller;

  /// How long typing has to pause before a search goes out.
  final Duration debounce;

  const RadioSearchView({
    super.key,
    required this.controller,
    this.debounce = const Duration(milliseconds: 400),
  });

  static Future<void> open(
    BuildContext context, {
    required RadioController controller,
  }) => Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => RadioSearchView(controller: controller)),
  );

  @override
  State<RadioSearchView> createState() => _RadioSearchViewState();
}

class _RadioSearchViewState extends State<RadioSearchView> {
  final _query = TextEditingController();
  Timer? _debounce;
  List<RadioStation>? _results;
  bool _searching = false;
  bool _failed = false;

  /// Bumped by each search, so only the latest one writes its results.
  int _latest = 0;

  RadioController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.removeListener(_onChanged);
    _query.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  void _onTyped(String _) {
    _debounce?.cancel();
    _debounce = Timer(widget.debounce, _search);
    setState(() {});
  }

  Future<void> _search() async {
    _debounce?.cancel();
    final term = _query.text.trim();
    final search = ++_latest;
    if (term.isEmpty) {
      setState(() {
        _results = null;
        _searching = false;
        _failed = false;
      });
      return;
    }
    setState(() {
      _searching = true;
      _failed = false;
    });
    try {
      final found = await _controller.service.search(term);
      if (!mounted || search != _latest) return;
      setState(() {
        _results = found;
        _searching = false;
      });
    } catch (e) {
      DiagnosticLog.instance.warning('radio', 'Search failed: $e');
      if (!mounted || search != _latest) return;
      setState(() {
        _results = null;
        _searching = false;
        _failed = true;
      });
    }
  }

  Future<void> _add(RadioStation station) async {
    final name = stationName(station);
    final saved = await _controller.add(station);
    showAppToast(
      message: saved != null ? m.radio.added(name) : m.radio.addFailed(name),
      kind: saved != null ? ToastKind.success : ToastKind.error,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: ValueListenableBuilder<TextEditingValue>(
          valueListenable: _query,
          builder: (context, value, _) => TextField(
            key: const ValueKey('radio-search-field'),
            controller: _query,
            autofocus: true,
            textDirection: value.text.isEmpty
                ? null
                : detectTextDirection(value.text),
            textInputAction: TextInputAction.search,
            onChanged: _onTyped,
            onSubmitted: (_) => _search(),
            decoration: InputDecoration(
              hintText: m.radio.searchHint,
              border: InputBorder.none,
            ),
          ),
        ),
        actions: [
          if (_query.text.isNotEmpty)
            IconButton(
              tooltip: m.common.clear,
              icon: const Icon(Icons.close_rounded),
              onPressed: () {
                _query.clear();
                _search();
              },
            ),
        ],
      ),
      body: _body(context),
    );
  }

  Widget _body(BuildContext context) {
    if (_searching && _results == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_failed) {
      return MusicMessage(
        icon: Icons.cloud_off_outlined,
        title: m.radio.searchFailed,
        action: TextButton(onPressed: _search, child: Text(m.common.retry)),
      );
    }
    final results = _results;
    if (results == null) {
      return MusicMessage(
        icon: Icons.travel_explore_rounded,
        title: m.radio.search,
        body: m.radio.searchPrompt,
      );
    }
    if (results.isEmpty) {
      return MusicMessage(
        icon: Icons.search_off_rounded,
        title: m.radio.noResults,
      );
    }
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Column(
      children: [
        if (_searching) const LinearProgressIndicator(minHeight: 2),
        Expanded(
          child: ReadableWidth(
            child: ListView.builder(
              padding: EdgeInsetsDirectional.only(bottom: bottom + 16),
              itemCount: results.length,
              itemBuilder: (context, i) {
                final station = results[i];
                final saved = _controller.isSaved(station.remoteUuid);
                final busy = _controller.isBusy(station.remoteUuid);
                return StationRow(
                  key: ValueKey('result-${station.remoteUuid}'),
                  station: station,
                  onTap: saved || busy ? null : () => _add(station),
                  trailing: saved
                      ? Tooltip(
                          message: m.radio.saved,
                          child: Icon(
                            Icons.check_circle_rounded,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        )
                      : busy
                      ? const SizedBox.square(
                          dimension: 24,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        )
                      : IconButton(
                          key: ValueKey('add-${station.remoteUuid}'),
                          tooltip: m.radio.addStation,
                          icon: const Icon(Icons.add_circle_outline_rounded),
                          onPressed: () => _add(station),
                        ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
