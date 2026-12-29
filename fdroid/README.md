# F-Droid build variant

F-Droid only accepts fully-FLOSS builds. The default app links Google Play services for the watch
link and bundles `flutter_avif`'s prebuilt native decoder, both of which disqualify the build. This
directory holds the pieces that swap them out so an F-Droid-eligible APK can be produced from the
same source tree.

## How the swap works

Flutter has no per-flavor package dependencies: any package listed in `pubspec.yaml` is compiled and
registered into **every** build. So a runtime flavor flag can't keep a non-FLOSS package out of the
F-Droid APK — the dependency itself has to differ. The swap is therefore done at build time by
[`tool/fdroid/apply.sh`](../tool/fdroid/apply.sh), which:

1. removes `flutter_avif` from `packages/jukebox_core/pubspec.yaml`, which is where it is declared —
   the AVIF-aware provider is shared with the watch;
2. overwrites `packages/jukebox_core/lib/widgets/avif_image.dart` with `fdroid/avif_image.dart` (the
   AVIF-free image widgets);
3. overwrites `android/app/src/main/kotlin/dev/casraf/jukebox/DataLayerChannel.kt` with
   `fdroid/DataLayerChannel.kt`, a stand-in that reports the watch link unavailable, and drops
   `play-services-wearable` and `wear-remote-interactions` from `android/app/build.gradle.kts`;
4. removes `flutter_chrome_cast` (the Google Cast SDK) from `pubspec.yaml` and its Cast entries
   (between `cast:begin` and `cast:end`) from `android/app/src/phone/AndroidManifest.xml`, and
   overwrites `lib/cast/chrome_cast_client.dart` with `fdroid/chrome_cast_client.dart`, which reports
   casting unsupported so no cast button shows.

Every `AvifNetworkImage` call site is shared and untouched. Each override file exposes the same
public API as the file it replaces (`AvifNetworkImage`/`AvifMemoryImage`/`AvifAware*Image`; the
`DataLayerChannel` class), so the shared code compiles against either.

### Why `flutter_avif` is removed, not swapped

`flutter_avif` decodes AVIF images, but it ships **prebuilt native blobs** (`libflutter_avif.so`, web
`.wasm`, etc.) with no buildable source. F-Droid's scanner deletes such blobs at build time, so its
rebuild lacks them while the reference APK still carries them — the reproducible check can never
match. There is no FLOSS drop-in, so the F-Droid variant drops AVIF support entirely:
`fdroid/avif_image.dart` keeps the same widgets but decodes with Flutter's built-in codecs
(JPEG/PNG/WebP/GIF) only. Nextcloud's preview endpoint transcodes to JPEG, so the common case is
unaffected.

`fdroid/**` is excluded from `flutter analyze` (see `analysis_options.yaml`). Once `apply.sh` copies
the files into place, they are analyzed and built normally.

## Building locally

```sh
make android-build-apk-fdroid    # apply swap + build split-per-ABI APKs
make android-release-apk-fdroid  # + copy to build/release/ as jukebox-<ver>-fdroid-<abi>.apk
make fdroid-revert               # restore the swapped files to the default build
```

`apply.sh` leaves the working tree modified. Run `make fdroid-revert` when done (CI builds in a fresh
checkout, so it doesn't need to).

A swapped tree builds the `phone` flavor only. `apply.sh` drops
`androidx.wear:wear-remote-interactions`, which the wear `MainActivity` imports, so
`make wear-build-apk` fails to compile until `make fdroid-revert` runs. That is deliberate: watch
pairing is the one feature a FLOSS build cannot carry, so a wear APK built from a swapped tree would
be wrong rather than merely limited.

## CI

The `build-android-fdroid` job in `.github/workflows/release.yml` runs on every release: it applies
the swap and uploads `jukebox-<version>-fdroid-<abi>.apk` alongside the normal APKs. Point the
F-Droid repository at those `-fdroid` artifacts, not the default ones. The job builds **one ABI at a
time** with `--target-platform`, the same way the `fdroiddata` recipe builds each versionCode — see
below.

## Reproducible builds

F-Droid verifies the published APK by rebuilding it from source and comparing byte-for-byte. Four
things have to match between the host that publishes the reference APK (CI) and the host that
rebuilds it (F-Droid):

### 1. No unverifiable prebuilt blobs

F-Droid's scanner strips any bundled binary it can't build from source. The `flutter_avif` removal
above exists for this reason: whatever the scanner deletes on F-Droid's side must be absent from the
reference APK too, or the two diverge.

### 2. Pinned dependencies

`apply.sh` changes the dependency set, so the default `pubspec.lock` no longer applies. A plain
`flutter pub get` would re-resolve transitives to whatever is newest at build time, so a rebuild
weeks later can pick up different versions than the reference APK and diverge. To pin it,
`tool/fdroid/pubspec.lock` holds the resolved post-swap lock; `apply.sh` copies it into place and
runs `flutter pub get --enforce-lockfile`.

Regenerate it whenever dependencies change:

```sh
make fdroid-lock   # re-resolves the swapped tree, rewrites tool/fdroid/pubspec.lock
```

Commit the result. `--enforce-lockfile` fails the build loudly if the committed lock ever drifts
from `pubspec.yaml`.

### 3. Identical build command (per-ABI, and flavored)

The `fdroiddata` recipe builds each ABI as its own versionCode with
`flutter build apk --release --flavor phone --split-per-abi --target-platform=<plat>`, collecting
`build/app/outputs/flutter-apk/app-<abi>-phone-release.apk`. A plain multi-ABI `--split-per-abi`
produces per-APK output that differs from the isolated per-ABI build, so CI and
`make android-build-apk-fdroid` build the three ABIs one at a time with the matching
`--target-platform` (`android-arm`, `android-arm64`, `android-x64`), running `flutter clean` between
them to keep each build isolated as F-Droid does.

**`--flavor phone` is not optional, and omitting it does not fail.** Gradle's `assembleRelease` is
the aggregate task over every flavor of the release build type, so a flavorless invocation assembles
_both_ flavors and writes `app-<abi>-phone-release.apk` and `app-<abi>-wear-release.apk`. It then
exits 0 announcing `✓ Built …/app-<abi>-release.apk` — a path it did not write. On a swapped tree it
does not get that far: `apply.sh` strips `wear-remote-interactions`, so assembling the wear flavor
fails to compile. The hazard is a warm tree with no swap applied, which is why
`android-build-apk-fdroid` runs `flutter clean` before each ABI.

### 4. Stable native build-ids

The linker stamps each compiled `.so` with a `.note.gnu.build-id` derived from the pre-strip binary,
so host-specific paths in the debug info give the same code a different build-id on a different
machine. `apply.sh` neutralises this by injecting `--build-id=none` into the link flags of every
**source-built** native lib's CMakeLists (`jni`).

**Because all four live in `apply.sh` (plus the committed lock and the CI/Make build commands), the
`fdroiddata` recipe stays reproducible only if it runs `tool/fdroid/apply.sh`** in its `prebuild` and
builds per-ABI with `--target-platform`.
