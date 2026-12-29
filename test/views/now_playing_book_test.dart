import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:jukebox/player/audiobook_kind.dart';
import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/podcast_kind.dart';
import 'package:jukebox/player/sleep_timer.dart';
import 'package:jukebox/services/audiobook_service.dart';
import 'package:jukebox/views/player/chapter_list.dart';
import 'package:jukebox/views/player/now_playing_view.dart';
import 'package:jukebox/views/player/player_scope.dart';
import 'package:jukebox_core/models/audiobook.dart';
import 'package:jukebox_core/models/podcast.dart';

import '../helpers/fake_audio_engine.dart';
import '../helpers/test_app.dart';

const minute = Duration(minutes: 1);

/// Book 9: an hour and five minutes over two files, in three chapters of
/// 20, 10 and 35 minutes; the first listened to.
const details = AudiobookDetails(
  book: Audiobook(
    id: 9,
    title: 'The Book',
    author: 'An Author',
    duration: 3900,
  ),
  files: [
    AudiobookFile(index: 0, name: 'a.mp3'),
    AudiobookFile(index: 1, name: 'b.mp3'),
  ],
  chapters: [
    AudiobookChapter(
      position: 0,
      title: 'Opening',
      fileIndex: 0,
      startMs: 0,
      durationMs: 1200000,
    ),
    AudiobookChapter(
      position: 1,
      title: 'Middle',
      fileIndex: 0,
      startMs: 1200000,
      durationMs: 600000,
    ),
    AudiobookChapter(
      position: 2,
      title: 'Ending',
      fileIndex: 1,
      startMs: 0,
      durationMs: 2100000,
    ),
  ],
  listened: {0},
);

class _Books extends AudiobookService {
  _Books() : super(cache: MemoryCacheStore());

  @override
  AudiobookDetails? cachedDetails(int bookId) => bookId == 9 ? details : null;
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  late FakeAudioEngine engine;
  late MemoryCacheStore cache;
  late PlayerController player;

  PlayerController build() => PlayerController(
    engine: engine,
    cache: cache,
    kinds: PlayableKinds([
      PodcastKind(
        stream: (e) => (uri: Uri.parse('https://x/${e.id}'), headers: {}),
      ),
      AudiobookKind(
        stream: (b, f) => (uri: Uri.parse('https://x/$b/$f'), headers: {}),
      ),
    ]),
    sleepFade: Duration.zero,
  );

  setUp(() {
    engine = FakeAudioEngine()..loadedDuration = null;
    cache = MemoryCacheStore();
    player = build();
  });

  tearDown(() => player.dispose());

  Widget host(Widget child) =>
      PlayerScope(player: player, child: wrapForTest(child));

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(host(const NowPlayingView()));
    await tester.pump();
  }

  final book = bookPlayable(details);

  testWidgets('heads with the chapter, the book and author beneath', (
    tester,
  ) async {
    await player.playItem(book);
    await player.seek(minute * 25);
    await open(tester);

    final title = find.byType(NowPlayingTitle);
    expect(
      find.descendant(of: title, matching: find.text('Middle')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: title, matching: find.text('The Book · An Author')),
      findsOneWidget,
    );
  });

  testWidgets('a Chapters tab sits beside Queue and Info for a book', (
    tester,
  ) async {
    await player.playItem(book);
    await open(tester);
    expect(find.text('Queue'), findsOneWidget);
    expect(find.text('Chapters'), findsOneWidget);
    expect(find.text('Info'), findsOneWidget);

    await tester.tap(find.text('Chapters'));
    await settle(tester);
    expect(find.byType(ChapterList), findsOneWidget);

    await tester.tap(find.text('Ending').last);
    await tester.pump();
    expect(player.position.value, minute * 30);
    expect(player.chapterIndex, 2);
  });

  testWidgets('an episode has no Chapters tab', (tester) async {
    await player.playEpisode(
      const PodcastEpisode(id: 1, title: 'Episode', duration: 600),
    );
    await open(tester);
    expect(find.text('Queue'), findsOneWidget);
    expect(find.text('Chapters'), findsNothing);
  });

  group('the chapter list', () {
    Future<void> show(WidgetTester tester) async {
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        host(ChapterList(player: player, service: _Books())),
      );
    }

    testWidgets('marks the chapter playing and ticks the ones listened', (
      tester,
    ) async {
      await player.playItem(book);
      await player.seek(minute * 22);
      await show(tester);

      expect(find.text('20:00'), findsOneWidget);
      expect(find.text('10:00'), findsOneWidget);
      expect(find.text('35:00'), findsOneWidget);
      final tick = find.ancestor(
        of: find.byIcon(Icons.check),
        matching: find.widgetWithText(ListTile, 'Opening'),
      );
      expect(tick, findsOneWidget);
      final playing = find.ancestor(
        of: find.byIcon(Icons.graphic_eq_rounded),
        matching: find.widgetWithText(ListTile, 'Middle'),
      );
      expect(playing, findsOneWidget);
      expect(
        tester
            .widget<ListTile>(find.widgetWithText(ListTile, 'Middle'))
            .selected,
        isTrue,
      );
    });

    testWidgets('a tap jumps to the chapter and plays it', (tester) async {
      await player.playItem(book);
      await player.pause();
      await show(tester);

      await tester.tap(find.text('Ending'));
      await tester.pump();
      expect(player.position.value, minute * 30);
      expect(player.isPlaying, isTrue);
      expect(
        find.ancestor(
          of: find.byIcon(Icons.graphic_eq_rounded),
          matching: find.widgetWithText(ListTile, 'Ending'),
        ),
        findsOneWidget,
      );
    });
  });

  group('the seek bar of a book', () {
    testWidgets('covers the chapter, with the book left beneath', (
      tester,
    ) async {
      await player.playItem(book);
      await player.seek(minute * 25);
      await open(tester);

      expect(find.text('5:00'), findsOneWidget);
      expect(find.text('-5:00'), findsOneWidget);
      expect(find.byKey(const ValueKey('whole-item-bar')), findsOneWidget);
      expect(find.text('40 min left in the book'), findsOneWidget);
      final slider = tester.widget<Slider>(find.byType(Slider));
      expect(slider.value, closeTo(0.5, 0.001));
    });

    testWidgets('a drag seeks within the chapter', (tester) async {
      await player.playItem(book);
      await player.seek(minute * 25);
      await open(tester);

      final slider = tester.widget<Slider>(find.byType(Slider));
      slider.onChangeEnd!(0.25);
      await tester.pump();
      expect(player.position.value, minute * 22 + const Duration(seconds: 30));
    });

    testWidgets('a tap on the times switches to the whole book, and stays', (
      tester,
    ) async {
      await player.playItem(book);
      await player.seek(minute * 25);
      await open(tester);

      await tester.tap(find.text('-5:00'));
      await tester.pump();
      expect(player.seekWholeItem, isTrue);
      expect(find.text('25:00'), findsOneWidget);
      expect(find.text('-40:00'), findsOneWidget);
      expect(find.byKey(const ValueKey('whole-item-bar')), findsNothing);
      expect(find.text('40 min left in the book'), findsOneWidget);

      // Remembered on this device by the next player.
      expect(build().seekWholeItem, isTrue);

      await tester.tap(find.text('-40:00'));
      await tester.pump();
      expect(player.seekWholeItem, isFalse);
      expect(find.text('-5:00'), findsOneWidget);
    });

    testWidgets('an episode has no book line', (tester) async {
      await player.playEpisode(
        const PodcastEpisode(id: 1, title: 'Episode', duration: 600),
      );
      await open(tester);
      expect(find.textContaining('left in the book'), findsNothing);
      expect(find.byKey(const ValueKey('whole-item-bar')), findsNothing);
    });
  });

  group('the sleep timer', () {
    testWidgets('offers the end of the chapter for a book', (tester) async {
      await player.playItem(book);
      await open(tester);

      await tester.tap(find.byTooltip('Sleep timer'));
      await settle(tester);
      await tester.tap(find.text('End of chapter'));
      await settle(tester);
      expect(player.sleepTimer.mode, SleepMode.endOfChapter);
      expect(find.text('End'), findsOneWidget);
      player.cancelSleepTimer();
    });

    testWidgets('not for an episode without chapters', (tester) async {
      await player.playEpisode(
        const PodcastEpisode(id: 1, title: 'Episode', duration: 600),
      );
      await open(tester);

      await tester.tap(find.byTooltip('Sleep timer'));
      await settle(tester);
      expect(find.text('End of episode'), findsOneWidget);
      expect(find.text('End of chapter'), findsNothing);
    });
  });
}
