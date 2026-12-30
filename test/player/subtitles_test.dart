import 'package:flutter_test/flutter_test.dart';

import 'package:jukebox/player/subtitles.dart';
import 'package:jukebox_core/models/video.dart';

import '../helpers/video_fixtures.dart';

void main() {
  group('WebVTT', () {
    test('reads cues, their tags and entities left out', () {
      final cues = parseWebVtt(englishVtt);
      expect(cues, hasLength(2));
      expect(cues.first.start, const Duration(seconds: 1));
      expect(cues.first.end, const Duration(seconds: 4));
      expect(cues.first.text, 'Hello there');
      expect(cues.last.start, const Duration(milliseconds: 5500));
      expect(cues.last.text, 'Second line\n& more');
    });

    test('reads hours, short times and CRLF, skipping broken cues', () {
      final cues = parseWebVtt(
        'WEBVTT\r\n\r\n01:00:00.000 --> 01:00:02.500 line:90%\r\nLate\r\n\r\n'
        '00:10.000 --> 00:12.000\r\nShort\r\n\r\n'
        '00:00:09.000 --> 00:00:08.000\r\nBackwards\r\n\r\n'
        '00:00:20.000 --> 00:00:21.000\r\n\r\n',
      );
      expect(cues.map((c) => c.text), ['Short', 'Late']);
      expect(cues.last.start, const Duration(hours: 1));
      expect(cues.last.end, const Duration(hours: 1, milliseconds: 2500));
    });

    test('says what shows at a moment, overlapping cues together', () {
      final cues = [
        const SubtitleCue(Duration(seconds: 1), Duration(seconds: 3), 'A'),
        const SubtitleCue(Duration(seconds: 2), Duration(seconds: 4), 'B'),
      ];
      expect(subtitleTextAt(cues, Duration.zero), isNull);
      expect(subtitleTextAt(cues, const Duration(seconds: 1)), 'A');
      expect(subtitleTextAt(cues, const Duration(milliseconds: 2500)), 'A\nB');
      expect(subtitleTextAt(cues, const Duration(seconds: 3)), 'B');
      expect(subtitleTextAt(cues, const Duration(seconds: 4)), isNull);
    });
  });

  group('choosing subtitles', () {
    const tracks = [
      VideoSubtitle(label: 'EN', language: 'en', url: 'u0'),
      VideoSubtitle(label: 'FR', language: 'fr', url: 'u1'),
    ];
    late FakeSubtitleSource source;
    late SubtitleController controller;

    setUp(() {
      source = FakeSubtitleSource(
        tracks: {7: tracks},
        texts: {
          '7:0': englishVtt,
          '7:1': 'WEBVTT\n\n00:01.000 --> 00:02.000\nBonjour\n',
        },
      );
      controller = SubtitleController(source: source);
    });

    test('lists a video\'s tracks with none showing, as on the web', () async {
      await controller.showVideo(7);
      expect(controller.tracks, tracks);
      expect(controller.selected, isNull);
      expect(controller.textAt(const Duration(seconds: 2)), isNull);
      expect(source.asked, ['list 7']);
    });

    test('shows the track picked, and none once turned off', () async {
      await controller.showVideo(7);
      await controller.select(1);
      expect(controller.selected, 1);
      expect(controller.textAt(const Duration(milliseconds: 1500)), 'Bonjour');

      await controller.select(0);
      expect(controller.textAt(const Duration(seconds: 2)), 'Hello there');

      await controller.select(null);
      expect(controller.selected, isNull);
      expect(controller.cues, isEmpty);
    });

    test('another video starts with its own tracks and none showing', () async {
      await controller.showVideo(7);
      await controller.select(0);
      await controller.showVideo(8);
      expect(controller.tracks, isEmpty);
      expect(controller.selected, isNull);
      expect(controller.cues, isEmpty);
    });

    test('a track that can\'t be read goes back to none', () async {
      final missing = SubtitleController(
        source: FakeSubtitleSource(tracks: {7: tracks}),
      );
      await missing.showVideo(7);
      await missing.select(0);
      expect(missing.selected, isNull);
      expect(missing.loading, isFalse);
    });

    test('an answer for a video no longer showing is dropped', () async {
      final pending = controller.showVideo(7);
      await controller.showVideo(null);
      await pending;
      expect(controller.tracks, isEmpty);
    });
  });
}
