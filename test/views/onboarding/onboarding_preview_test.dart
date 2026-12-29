import 'package:flutter_test/flutter_test.dart';
import 'package:jukebox/views/onboarding/onboarding_pages.dart';

// The dev "Show onboarding" picker lists the actual page versions, and picking
// one previews *that* version's what's-new. That relies on
// onboardingPreviewLastSeen seeding last-seen just below the picked version.

void main() {
  test('pickable versions are the page keys, newest first', () {
    final versions = kDevOnboardingPickableVersions;
    // Every offered version is a real page bucket.
    expect(versions.toSet(), kAppOnboardingPages.keys.toSet());
    final sortedDesc = [...versions]
      ..sort((a, b) => b.compareTo(a)); // string sort is fine for these keys
    expect(versions, sortedDesc);
  });

  test('a version with no page bucket below it previews from the start', () {
    expect(onboardingPreviewLastSeen('0.1.0'), '0.0.0');
  });
}
