import 'package:jukebox_core/models/podcast.dart';
import 'package:jukebox_core/services/api_client.dart';

/// A link that streams one episode with no sign-in, until it expires.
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

/// `POST /stream-links` for [episode]. Throws [StreamLinksUnavailable] when
/// the server is too old to have the endpoint.
Future<SignedLink> signEpisodeLink(
  PodcastEpisode episode, {
  ApiClient? api,
}) async {
  try {
    return await (api ?? ApiClient.instance)
        .post<Map<String, dynamic>, SignedLink>(
          '/stream-links',
          body: {'kind': 'podcast', 'item': '${episode.id}'},
          fromJson: SignedLink.fromJson,
        );
  } on ApiException catch (e) {
    if (e.statusCode == 404 || e.statusCode == 405) {
      throw StreamLinksUnavailable(e.statusCode);
    }
    rethrow;
  }
}
