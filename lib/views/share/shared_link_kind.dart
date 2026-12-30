/// What a link shared into the app points at, as far as Jukebox can use it.
enum SharedLinkKind {
  podcast,
  youtubeVideo,
  youtubeChannel,
  youtubePlaylist,
  radioStream,
  unsupported,
}

const _youtubeHosts = {
  'youtube.com',
  'music.youtube.com',
  'youtube-nocookie.com',
};

/// Podcast directories whose show links are handed to the server as they
/// are: it reads a feed from whatever address it is given.
const _podcastDirectoryHosts = {
  'podcasts.apple.com',
  'itunes.apple.com',
  'overcast.fm',
  'pca.st',
  'pocketcasts.com',
  'castbox.fm',
  'podcastaddict.com',
  'castro.fm',
  'podcastindex.org',
};

/// Hosts that serve nothing but podcast feeds under paths that don't say so.
const _feedHosts = {'omnycontent.com', 'libsyn.com'};

const _feedExtensions = {'xml', 'rss', 'atom', 'rdf'};
const _feedSegments = {'rss', 'feed', 'feeds', 'atom', 'podcast.rss'};
const _playlistExtensions = {'m3u', 'm3u8', 'pls', 'asx', 'xspf'};
const _streamExtensions = {'mp3', 'aac', 'aacp', 'ogg', 'oga', 'opus'};
const _streamHostMarkers = [
  'stream',
  'icecast',
  'shoutcast',
  'streamtheworld.com',
  'zeno.fm',
  'radio.co',
  'radiojar.com',
];
const _streamSegments = {';', 'stream'};

/// Sorts a shared [link] into what the app can offer for it.
///
/// YouTube is recognised by its address shapes, a radio stream by its
/// playlist or audio file extension or a streaming host, and a podcast by a
/// feed-looking address or a directory link. Anything else is
/// [SharedLinkKind.unsupported]: offering to subscribe to an arbitrary page
/// would only trade a clear answer for a server error.
SharedLinkKind classifySharedLink(Uri link) {
  final scheme = link.scheme.toLowerCase();
  if ((scheme != 'http' && scheme != 'https') || link.host.isEmpty) {
    return SharedLinkKind.unsupported;
  }
  final host = _bareHost(link.host);
  final segments = [
    for (final s in link.pathSegments)
      if (s.isNotEmpty) s,
  ];
  final last = segments.isEmpty ? '' : segments.last.toLowerCase();
  final extension = last.contains('.') ? last.split('.').last : '';

  if (host == 'youtu.be') {
    return segments.isEmpty
        ? SharedLinkKind.unsupported
        : SharedLinkKind.youtubeVideo;
  }
  if (_youtubeHosts.contains(host)) return _youtubeKind(link, segments);

  if (_playlistExtensions.contains(extension)) {
    return SharedLinkKind.radioStream;
  }

  if (_podcastDirectoryHosts.contains(host)) return SharedLinkKind.podcast;
  if (_feedExtensions.contains(extension) ||
      segments.any((s) => _feedSegments.contains(s.toLowerCase())) ||
      host.startsWith('feed.') ||
      host.startsWith('feeds.') ||
      host.startsWith('rss.') ||
      _feedHosts.any((h) => host == h || host.endsWith('.$h')) ||
      _queryAsksForFeed(link)) {
    return SharedLinkKind.podcast;
  }

  if (_streamExtensions.contains(extension) ||
      _streamHostMarkers.any(host.contains) ||
      segments.any((s) => _streamSegments.contains(s.toLowerCase())) ||
      // Icecast and Shoutcast servers listen on their own port.
      (link.hasPort && link.port != 80 && link.port != 443)) {
    return SharedLinkKind.radioStream;
  }
  return SharedLinkKind.unsupported;
}

String _bareHost(String host) {
  var h = host.toLowerCase();
  for (final prefix in const ['www.', 'm.']) {
    if (h.startsWith(prefix)) h = h.substring(prefix.length);
  }
  return h;
}

bool _queryAsksForFeed(Uri link) {
  final format = link.queryParameters['format']?.toLowerCase();
  return format == 'rss' || format == 'atom' || format == 'xml';
}

SharedLinkKind _youtubeKind(Uri link, List<String> segments) {
  if (segments.isEmpty) return SharedLinkKind.unsupported;
  final first = segments.first.toLowerCase();
  final query = link.queryParameters;
  switch (first) {
    case 'watch':
      if ((query['v'] ?? '').isNotEmpty) return SharedLinkKind.youtubeVideo;
      if ((query['list'] ?? '').isNotEmpty) {
        return SharedLinkKind.youtubePlaylist;
      }
      return SharedLinkKind.unsupported;
    case 'shorts' || 'live' || 'embed' || 'v':
      return segments.length > 1
          ? SharedLinkKind.youtubeVideo
          : SharedLinkKind.unsupported;
    case 'playlist':
      return (query['list'] ?? '').isNotEmpty
          ? SharedLinkKind.youtubePlaylist
          : SharedLinkKind.unsupported;
    case 'channel' || 'c' || 'user':
      return segments.length > 1
          ? SharedLinkKind.youtubeChannel
          : SharedLinkKind.unsupported;
    case 'feeds':
      return (query['channel_id'] ?? '').isNotEmpty
          ? SharedLinkKind.youtubeChannel
          : SharedLinkKind.unsupported;
  }
  if (first.startsWith('@') && first.length > 1) {
    return SharedLinkKind.youtubeChannel;
  }
  return SharedLinkKind.unsupported;
}
