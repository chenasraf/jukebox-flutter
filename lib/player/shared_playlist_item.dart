import 'package:jukebox_core/services/api_client.dart';

import 'package:jukebox/player/playable.dart';
import 'package:jukebox/player/playable_kinds.dart';

/// Where a path the server hands out streams from, with the headers that
/// sign it in.
typedef SharedStream = StreamSource Function(String path);

StreamSource serverSharedStream(String path) {
  final api = ApiClient.instance;
  return (uri: api.buildUri(path), headers: api.authHeaders);
}

/// An item of a playlist someone else owns and shared. The owner's songs,
/// episodes and chapters aren't the listener's to stream by their own ids,
/// so it plays from the stream the share hands out for it, and keeps no
/// progress, download or receiver link of its own.
class SharedPlaylistItem extends Playable {
  SharedPlaylistItem({
    required super.kind,
    required String id,
    required String streamPath,
    super.title,
    super.subtitle,
    super.cover,
    super.duration,
    Duration start = Duration.zero,
    Duration? end,
  }) : super(
         id: '$idPrefix$id',
         files: [PlayableFile(ref: streamPath, start: start, end: end)],
       );

  /// Sets its id apart from the kind's own items, which the item's kind
  /// would otherwise take it for.
  static const idPrefix = 'shared/';

  String get streamPath => files.single.ref;

  @override
  Map<String, dynamic> toJson() => {...super.toJson(), 'via_share': true};

  static bool isSaved(Map<String, dynamic> json) => json['via_share'] == true;

  static SharedPlaylistItem? fromJson(Map<String, dynamic> json) {
    final item = Playable.fromJson(json);
    if (item == null || item.files.length != 1) return null;
    final id = item.id.startsWith(idPrefix)
        ? item.id.substring(idPrefix.length)
        : item.id;
    final file = item.files.single;
    return SharedPlaylistItem(
      kind: item.kind,
      id: id,
      streamPath: file.ref,
      title: item.title,
      subtitle: item.subtitle,
      cover: item.cover,
      duration: item.duration,
      start: file.start,
      end: file.end,
    );
  }
}
