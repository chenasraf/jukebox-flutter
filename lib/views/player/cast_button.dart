import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/utils/text_direction.dart';

import 'package:jukebox/cast/cast_session.dart';
import 'package:jukebox/widgets/context_menu.dart';

/// The cast button: whether devices were found, a session being set up, or
/// one up. Opens the picker. Shows nothing where the app can't cast.
class CastButton extends StatefulWidget {
  /// The app's casting when null.
  final CastSession? session;
  final Color? color;

  const CastButton({super.key, this.session, this.color});

  @override
  State<CastButton> createState() => _CastButtonState();
}

class _CastButtonState extends State<CastButton> {
  CastSession? get _session => widget.session ?? CastSession.maybeInstance;

  @override
  void initState() {
    super.initState();
    _session?.start();
  }

  @override
  Widget build(BuildContext context) {
    final session = _session;
    if (session == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: session,
      builder: (context, _) {
        final cs = Theme.of(context).colorScheme;
        final color = widget.color ?? cs.onSurface;
        if (session.block == CastBlock.youTube) {
          return IconButton(
            tooltip: m.cast.notForYouTube,
            onPressed: null,
            icon: const Icon(Icons.cast_rounded),
          );
        }
        final name = session.device?.name ?? '';
        void open() => showCastPicker(context, session: session);
        if (session.phase == CastPhase.connecting) {
          return IconButton(
            tooltip: m.cast.connectingTo(name),
            onPressed: open,
            icon: SizedBox.square(
              dimension: 24,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(Icons.cast_rounded, color: color, size: 20),
                  SizedBox.square(
                    dimension: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: cs.primary,
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        if (session.isConnected) {
          return IconButton(
            tooltip: m.cast.castingTo(name),
            onPressed: open,
            icon: Icon(Icons.cast_connected_rounded, color: cs.primary),
          );
        }
        final found = session.devices.isNotEmpty;
        return IconButton(
          tooltip: found ? m.cast.cast : m.cast.searching,
          onPressed: open,
          icon: Icon(
            Icons.cast_rounded,
            color: found ? color : color.withValues(alpha: 0.45),
          ),
        );
      },
    );
  }
}

/// The cast entry for a player's menu: pick a device, or stop casting while
/// a session is up. Null where the app can't cast or what is queued can't be.
ContextMenuAction? castMenuAction(BuildContext context, {CastSession? using}) {
  final session = using ?? CastSession.maybeInstance;
  if (session == null || session.block != null) return null;
  session.start();
  if (session.isConnected) {
    return ContextMenuAction(
      icon: Icons.cast_connected_rounded,
      label: m.cast.stopCasting,
      onSelected: session.disconnect,
    );
  }
  return ContextMenuAction(
    icon: Icons.cast_rounded,
    label: m.cast.pickerTitle,
    onSelected: () => showCastPicker(context, session: session),
  );
}

Future<void> showCastPicker(BuildContext context, {CastSession? session}) {
  final cast = session ?? CastSession.maybeInstance;
  if (cast == null) return Future.value();
  cast.start();
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => CastPicker(session: cast),
  );
}

/// The device list, with what casting needs and, when a cast couldn't
/// start, which of those needs failed.
class CastPicker extends StatelessWidget {
  final CastSession session;

  /// The server's host, as named in the requirements; the signed-in
  /// server's when null.
  final String? serverHost;

  const CastPicker({super.key, required this.session, this.serverHost});

  String? get _host {
    if (serverHost != null) return serverHost;
    final server = AuthService.instance.credentials?.serverUrl;
    final host = server == null ? null : Uri.tryParse(server)?.host;
    return host == null || host.isEmpty ? null : host;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return ListenableBuilder(
      listenable: session,
      builder: (context, _) {
        final failure = session.failure;
        final connected = session.isConnected;
        final connecting = session.phase == CastPhase.connecting;
        final host = _host;
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.fromSTEB(0, 0, 0, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 24, 8),
                  child: Text(
                    m.cast.pickerTitle,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                if (failure != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 8),
                    child: Material(
                      color: cs.errorContainer,
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsetsDirectional.all(12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.error_outline_rounded,
                              color: cs.onErrorContainer,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    m.cast.cantStart,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      color: cs.onErrorContainer,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    failure.message,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: cs.onErrorContainer,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                if (connected) ...[
                  ListTile(
                    leading: Icon(
                      Icons.cast_connected_rounded,
                      color: cs.primary,
                    ),
                    title: _DeviceName(
                      m.cast.castingTo(session.device?.name ?? ''),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 16,
                    ),
                    child: FilledButton.tonalIcon(
                      onPressed: session.disconnect,
                      icon: const Icon(Icons.stop_rounded),
                      label: Text(m.cast.stopCasting),
                    ),
                  ),
                ] else ...[
                  for (final device in session.devices)
                    ListTile(
                      leading: const Icon(Icons.tv_rounded),
                      title: _DeviceName(device.name),
                      subtitle: device.model == null
                          ? null
                          : Text(device.model!),
                      trailing: connecting && session.device == device
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : null,
                      onTap: connecting ? null : () => session.connect(device),
                    ),
                  if (session.devices.isEmpty)
                    ListTile(
                      leading: const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      title: Text(m.cast.searching),
                    ),
                ],
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(24, 12, 24, 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: cs.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          host == null
                              ? m.cast.requirementsNoHost
                              : m.cast.requirements(host),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DeviceName extends StatelessWidget {
  final String text;

  const _DeviceName(this.text);

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: detectTextDirection(text),
    child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis),
  );
}

/// What the mini player says under the title while casting: which device
/// has the episode.
String? castSubtitle({CastSession? using}) {
  final session = using ?? CastSession.maybeInstance;
  if (session == null || !session.isConnected) return null;
  final name = session.device?.name;
  return name == null || name.isEmpty ? null : m.cast.onDevice(name);
}
