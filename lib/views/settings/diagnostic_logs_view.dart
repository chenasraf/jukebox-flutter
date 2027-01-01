import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/services/diagnostic_log.dart';
import 'package:jukebox/services/diagnostic_report.dart';
import 'package:jukebox/utils/app_toast.dart';
import 'package:jukebox/views/settings/settings_tiles.dart';

class DiagnosticLogsView extends StatefulWidget {
  /// Drawn beside the settings sidebar rather than as a screen of its own, so
  /// the actions an app bar would carry sit beside the filters instead.
  final bool embedded;

  const DiagnosticLogsView({super.key, this.embedded = false});

  @override
  State<DiagnosticLogsView> createState() => _DiagnosticLogsViewState();
}

class _DiagnosticLogsViewState extends State<DiagnosticLogsView> {
  var _problemsOnly = false;

  List<LogEntry>? _entries;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final entries = await DiagnosticLog.instance.entries();
    if (mounted) setState(() => _entries = entries);
  }

  Future<void> _copy() async {
    final report = await DiagnosticReport.build();
    await Clipboard.setData(ClipboardData(text: report));
    if (!mounted) return;
    showAppToast(
      message: m.settings.diagnostics.copied,
      kind: ToastKind.success,
    );
  }

  Future<void> _share(BuildContext anchor) async {
    // An iPad presents the share sheet as a popover, which needs an origin.
    final box = anchor.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    try {
      final report = await DiagnosticReport.build();
      final stamp = DateFormat('yyyyMMdd-HHmmss').format(DateTime.now());
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/jukebox-diagnostics-$stamp.txt');
      await file.writeAsString(report);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'text/plain')],
          sharePositionOrigin: origin,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      showAppToast(
        message: m.settings.diagnostics.shareFailed,
        kind: ToastKind.error,
      );
    }
  }

  Future<void> _clear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(m.settings.diagnostics.clearTitle),
        content: Text(m.settings.diagnostics.clearBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(m.common.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(m.common.clear),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await DiagnosticLog.instance.clear();
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final diagnostics = m.settings.diagnostics;
    final actions = [
      IconButton(
        tooltip: m.common.copy,
        icon: const Icon(Icons.copy_outlined),
        onPressed: _copy,
      ),
      Builder(
        builder: (anchor) => IconButton(
          tooltip: diagnostics.share,
          icon: Icon(Icons.adaptive.share),
          onPressed: () => _share(anchor),
        ),
      ),
      IconButton(
        tooltip: m.common.clear,
        icon: const Icon(Icons.delete_outline),
        onPressed: _clear,
      ),
    ];
    return Scaffold(
      appBar: widget.embedded
          ? null
          : AppBar(title: Text(diagnostics.title), actions: actions),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16),
          SettingsSectionBody(diagnostics.body),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 8),
            child: Row(
              children: [
                Expanded(child: _filters()),
                if (widget.embedded) ...actions,
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(child: _body()),
        ],
      ),
    );
  }

  Widget _filters() {
    final diagnostics = m.settings.diagnostics;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        FilterChip(
          label: Text(diagnostics.problemsOnly),
          selected: _problemsOnly,
          onSelected: (v) => setState(() => _problemsOnly = v),
        ),
      ],
    );
  }

  Widget _body() {
    final diagnostics = m.settings.diagnostics;
    final all = _entries;
    if (all == null) return const Center(child: CircularProgressIndicator());
    final shown = [
      for (final e in all.reversed)
        if (!_problemsOnly || e.level != LogLevel.info) e,
    ];
    if (shown.isEmpty) return _Message(diagnostics.empty);
    return ListView.separated(
      padding: const EdgeInsetsDirectional.only(bottom: 24),
      itemCount: shown.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (_, i) => _EntryTile(shown[i]),
    );
  }
}

class _Message extends StatelessWidget {
  final String text;

  const _Message(this.text);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(24),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  final LogEntry entry;

  const _EntryTile(this.entry);

  static final _time = DateFormat('MMM d, HH:mm:ss');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = switch (entry.level) {
      LogLevel.info => scheme.onSurfaceVariant,
      LogLevel.warning => scheme.tertiary,
      LogLevel.error => scheme.error,
    };
    final meta = theme.textTheme.labelSmall?.copyWith(color: color);
    // Log text is code-like and English whatever the app's language, so it
    // reads left to right even in an RTL locale.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${_time.format(entry.time.toLocal())}  ${entry.level.name}  '
              '${entry.tag}',
              style: meta,
            ),
            const SizedBox(height: 2),
            SelectableText(
              entry.message,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
