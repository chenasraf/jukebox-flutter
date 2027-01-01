# Jukebox

[![Discord](https://img.shields.io/badge/Discord-Join-5865F2?logo=discord&logoColor=white)](https://discord.gg/XXX)

A Flutter client for [Nextcloud Jukebox](https://github.com/chenasraf/nextcloud-jukebox) — music,
podcasts, audiobooks, radio, videos and YouTube from your self-hosted Nextcloud, on your phone and
your desktop.

## Features

- **Podcasts** — every subscription and episode, with your place synced across devices.
- **Audiobooks** — chapters, bookmarks with notes, and browsing by series or author.
- **Music** — albums, artists, tracks and genres, gapless playback and synced lyrics.
- **Radio** — your stations live, with the song that's on.
- **Videos & YouTube** — your videos and series with subtitles, and the YouTube channels you follow.
- **Playlists** — play, create, edit and reorder them.
- **Offline** — download episodes and books, and changes made offline sync once the server is back.
- **Background playback** — lock screen, headphone and media key controls, and Chromecast on
  mobile.
- **Share into the app** — send a podcast, radio or YouTube link from another app to save it on
  your server.
- **Self-hosted** — connects directly to your own Nextcloud server via Login Flow v2, including
  servers with self-signed certificates or a plain `http://` address.

## Requirements

A Nextcloud server with the [Jukebox server app](https://github.com/chenasraf/nextcloud-jukebox)
installed.

If you have issues regarding the core app for Nextcloud, please open the issue on the repo linked
above. This repository is specifically for the companion mobile/desktop apps.

## Installation

### Google Play & F-Droid

- [Install from Google Play](https://play.google.com/store/apps/details?id=dev.casraf.jukebox)
- [Install from F-Droid](https://f-droid.org/en/packages/dev.casraf.jukebox/)

### Beta testing

Want early access to new features? Join the beta program:

1. Visit the [beta opt-in page](https://play.google.com/apps/testing/dev.casraf.jukebox) on your
   Android device.
2. Tap **Become a tester**.
3. Install or update Jukebox from the
   [Play Store listing](https://play.google.com/store/apps/details?id=dev.casraf.jukebox) — you'll
   automatically receive beta builds.

It may take a few minutes for your tester status to propagate.

### Manual (APK)

Download the latest APK from the
[latest release](https://github.com/chenasraf/jukebox-flutter/releases/latest) and sideload onto
your device.

### App Store (iOS/macOS)

[Install from the App Store](https://apps.apple.com/us/app/jukebox-for-nextcloud/idXXX)

### Linux

Download `jukebox-<version>-linux-x64.tar.gz` from the
[latest release](https://github.com/chenasraf/jukebox-flutter/releases/latest), then extract and run
it:

```bash
tar -xzf jukebox-<version>-linux-x64.tar.gz -C ~/jukebox
~/jukebox/jukebox
```

The bundle requires the GTK 3 and libsecret runtime libraries, which are already present on most
desktop distributions (`libgtk-3-0` and `libsecret-1-0` if you need to install them manually).

### Windows

Download `jukebox-<version>-windows-x64.zip` from the
[latest release](https://github.com/chenasraf/jukebox-flutter/releases/latest), extract it anywhere,
and run `jukebox.exe`. The build is unsigned, so Windows SmartScreen may warn on first launch —
choose **More info → Run anyway**.

## Development

Setup, workflow, project layout, the i18n guide, and coding/commit conventions live in
**[DEVELOPMENT.md](DEVELOPMENT.md)**. Quick start:

```bash
make get            # install dependencies
make install-hooks  # install git hooks
make i18n           # generate i18n code
make run            # run in debug mode
```

Translations are very welcome — see the [i18n guide](DEVELOPMENT.md#internationalization-i18n).

## Privacy

Jukebox is a self-hosted client with no analytics, ads or tracking. Your library and history live on
your Nextcloud server; outside services are contacted only for features that need them, such as
YouTube and radio search. See the [privacy policy](https://casraf.dev/jukebox-privacy-policy) for
details.

## Contributing

I am developing this app on my free time, so any support, whether code, issues, or just stars is
very helpful to sustaining its life. If you are feeling incredibly generous and would like to donate
just a small amount to help sustain this project, I would be very very thankful!

<a href='https://ko-fi.com/casraf' target='_blank'>
  <img height='36' style='border:0px;height:36px;'
    src='https://cdn.ko-fi.com/cdn/kofi1.png?v=3'
    alt='Buy Me a Coffee at ko-fi.com' />
</a>

I welcome any issues or pull requests on GitHub. If you find a bug, or would like a new feature,
don't hesitate to open an appropriate issue and I will do my best to reply promptly.

Ready to hack on it? See **[DEVELOPMENT.md](DEVELOPMENT.md)** for the dev setup, workflow, and
contribution guide.

## License

This app is licensed under the [MIT](LICENSE) license.
