import 'package:jukebox/views/share/shared_link_kind.dart';

final _channelId = RegExp(r'^UC[\w-]{22}$');
final _handle = RegExp(r'^@[\w.-]+$');
final _videoId = RegExp(r'^[\w-]{11}$');

/// What text typed or pasted into the add dialog names, as the server reads
/// it: a link the share screen recognises, a bare `@handle` or `UC…` channel
/// id, or a bare video id. Null for anything else.
SharedLinkKind? classifyYouTubeInput(String text) {
  final input = text.trim();
  if (input.isEmpty) return null;
  if (_handle.hasMatch(input) || _channelId.hasMatch(input)) {
    return SharedLinkKind.youtubeChannel;
  }
  if (_videoId.hasMatch(input)) return SharedLinkKind.youtubeVideo;
  final withScheme = input.contains('://') ? input : 'https://$input';
  final uri = Uri.tryParse(withScheme);
  if (uri == null || uri.host.isEmpty) return null;
  final kind = classifySharedLink(uri);
  return switch (kind) {
    SharedLinkKind.youtubeVideo ||
    SharedLinkKind.youtubeChannel ||
    SharedLinkKind.youtubePlaylist => kind,
    _ => null,
  };
}
