import 'package:jukebox/downloads/stream_links.dart';
import 'package:jukebox/player/playable.dart';
import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/player/playback_settings.dart';
import 'package:jukebox/player/player_event.dart';

/// Audiobook support for tests: each file streams from the server's `book/`
/// path by its ref, links are signed per file, skips use the audiobook
/// intervals, and every event routed to it lands in [events].
class TestBookKind extends PlayableKindSupport {
  final events = <PlayerEvent>[];
  final signed = <String>[];
  var _links = 0;

  @override
  PlayableKind get kind => PlayableKind.audiobook;

  @override
  StreamSource locate(Playable item, int file) => (
    uri: Uri.parse('https://cloud.example/book/${item.files[file].ref}'),
    headers: const {'Authorization': 'Basic abc'},
  );

  @override
  Future<SignedLink> sign(Playable item, int file) async {
    final ref = item.files[file].ref;
    signed.add(ref);
    return SignedLink(
      Uri.parse('https://cloud.example/s/$ref?t=${++_links}'),
      DateTime.utc(2026, 12, 29, 18),
    );
  }

  @override
  SkipIntervals skips(SkipSettings settings) => settings.audiobook;

  @override
  late final PlaybackReporter reporter = _Recorder(events);
}

class _Recorder implements PlaybackReporter {
  _Recorder(this.events);
  final List<PlayerEvent> events;

  @override
  void onEvent(PlayerEvent event) => events.add(event);

  @override
  void onAppExit() {}
}

const minute = Duration(minutes: 1);

/// Two files, 30 and 20 minutes, with chapters at 0 and 15 minutes into the
/// first and 5 and 12 minutes into the second.
const book = Playable(
  kind: PlayableKind.audiobook,
  id: '7',
  title: 'The Book',
  subtitle: 'An Author',
  cover: 'https://covers.example/book.jpg',
  duration: Duration(minutes: 50),
  files: [
    PlayableFile(ref: '7:0', duration: Duration(minutes: 30)),
    PlayableFile(ref: '7:1', duration: Duration(minutes: 20)),
  ],
  chapters: [
    PlayableChapter(title: 'One', fileIndex: 0, start: Duration.zero),
    PlayableChapter(title: 'Two', fileIndex: 0, start: Duration(minutes: 15)),
    PlayableChapter(title: 'Three', fileIndex: 1, start: Duration(minutes: 5)),
    PlayableChapter(title: 'Four', fileIndex: 1, start: Duration(minutes: 12)),
  ],
);

/// One chapter of a book on its own: minutes 10 to 15 of a file.
const chapterClip = Playable(
  kind: PlayableKind.audiobook,
  id: '7:0:2',
  title: 'Two',
  files: [
    PlayableFile(
      ref: '7:0',
      duration: Duration(minutes: 30),
      start: Duration(minutes: 10),
      end: Duration(minutes: 15),
    ),
  ],
);
