import 'package:flutter_test/flutter_test.dart';
import 'package:jukebox_wear/jukebox_wear.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final link = WearDeepLink.instance;

  setUp(link.take);

  test('reads the launch link out of the entrypoint arguments', () {
    link.markFrom(['round', 'jukebox://home/7']);

    expect(link.pending, Uri.parse('jukebox://home/7'));
  });

  test('does not depend on the shape argument coming first', () {
    link.markFrom(['jukebox://home/7', 'round']);

    expect(link.pending, Uri.parse('jukebox://home/7'));
  });

  test('a launch with nothing but a shape is not a request', () {
    link.markFrom(['square']);

    expect(link.pending, isNull);
  });

  test('a url that is not one of ours is not a request', () {
    link.markFrom(['round', 'https://example.test/home/7']);

    expect(link.pending, isNull);
  });

  test('a link naming nowhere is not a request', () {
    link.markFrom(['round', 'jukebox:']);

    expect(link.pending, isNull);
  });

  test('taking a request clears it, so it is acted on once', () {
    link.markFrom(['jukebox://home']);

    expect(link.take(), isNotNull);
    expect(link.take(), isNull);
  });
}
