import 'package:flutter_test/flutter_test.dart';
import 'package:jukebox/views/onboarding/onboarding_pages.dart';

// What's new per platform and per last-seen version. Each version is pinned,
// so lengthening one is a deliberate edit to this file.

const _phone = OnboardingAudience(isAndroid: true, isDesktop: false);
const _desktop = OnboardingAudience(isAndroid: false, isDesktop: true);

void main() {
  test('a new user gets no What\'s new', () {
    expect(resolveWhatsNewPages(null, audience: _phone), isEmpty);
  });

  test('with no pages on record, an update has nothing to show', () {
    expect(resolveWhatsNewPages('0.1.0', audience: _phone), isEmpty);
    expect(resolveLatestWhatsNewPages(audience: _desktop), isEmpty);
  });

  test('seeing the pages records at least the newest version', () {
    expect(onboardingMarkSeenVersion('0.2.1'), '0.2.1');
    expect(hasPendingOnboardingCandidates('0.1.0'), isFalse);
    expect(hasPendingOnboardingCandidates(null), isTrue);
  });

  test('a version adds at most three pages per platform', () {
    const platforms = [
      _phone,
      OnboardingAudience(isAndroid: false, isDesktop: false),
      _desktop,
    ];
    for (final MapEntry(key: version, value: pages)
        in kAppOnboardingPages.entries) {
      for (final audience in platforms) {
        final shown = pages.where(
          (p) => p.showWhen == null || p.showWhen!(audience),
        );
        expect(shown.length, lessThanOrEqualTo(3), reason: version);
      }
    }
  });
}
