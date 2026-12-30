import 'package:jukebox_core/models/podcast.dart';
import 'package:jukebox_core/services/api_client.dart';

import 'package:jukebox/player/playable.dart';

/// A link that streams one file with no sign-in, until it expires.
class SignedLink {
  final Uri uri;
  final DateTime expires;

  const SignedLink(this.uri, this.expires);

  factory SignedLink.fromJson(Map<String, dynamic> json) => SignedLink(
    Uri.parse(json['url'] as String),
    DateTime.fromMillisecondsSinceEpoch(
      (json['expires'] as num).toInt() * 1000,
      isUtc: true,
    ),
  );
}

/// The server has no signed stream links to give.
class StreamLinksUnavailable implements Exception {
  final int statusCode;
  const StreamLinksUnavailable(this.statusCode);

  @override
  String toString() => 'Stream links unavailable ($statusCode)';
}

typedef StreamLinkSigner = Future<SignedLink> Function(PodcastEpisode episode);

/// Signs file [fileIndex] of book [bookId].
typedef BookLinkSigner = Future<SignedLink> Function(int bookId, int fileIndex);

/// Signs file [file] of [item].
typedef PlayableLinkSigner =
    Future<SignedLink> Function(Playable item, int file);

/// `POST /stream-links` for [item] of [kind]: an episode's id, a book's
/// `bookId:fileIndex`, a track's, video's or station's id. Throws
/// [StreamLinksUnavailable] when the server is too old to have the endpoint.
Future<SignedLink> signStreamLink(
  String kind,
  String item, {
  ApiClient? api,
}) async {
  try {
    return await (api ?? ApiClient.instance)
        .post<Map<String, dynamic>, SignedLink>(
          '/stream-links',
          body: {'kind': kind, 'item': item},
          fromJson: SignedLink.fromJson,
        );
  } on ApiException catch (e) {
    if (e.statusCode == 404 || e.statusCode == 405) {
      throw StreamLinksUnavailable(e.statusCode);
    }
    rethrow;
  }
}

Future<SignedLink> signEpisodeLink(PodcastEpisode episode, {ApiClient? api}) =>
    signStreamLink(PlayableKind.podcast.name, '${episode.id}', api: api);

Future<SignedLink> signBookFileLink(
  int bookId,
  int fileIndex, {
  ApiClient? api,
}) =>
    signStreamLink(PlayableKind.audiobook.name, '$bookId:$fileIndex', api: api);
