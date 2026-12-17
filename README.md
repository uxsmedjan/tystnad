<p align="center"><img src="docs/icon.png" width="120" height="120" alt="Tystnad app icon"></p>

<h1 align="center">Tystnad</h1>

<p align="center">Keep Music from staying open when a media key or headset launches it. Allow one launch when you want to listen.</p>

<p align="center">macOS 14+ · English and Swedish · No third-party packages · MIT</p>

## Requirements

- macOS 14 or later. Tystnad is developed on macOS 27.
- Xcode 26 or later to build, for the Icon Composer icon.

## Install

There is no prebuilt release, so build it from source:

```sh
git clone https://github.com/uxsmedjan/tystnad.git
cd tystnad
./build.sh --install
```

`--install` builds the app for your Mac, copies it to `/Applications` and starts it. Tystnad runs in the menu bar and has no Dock icon. The build uses an ad hoc signature.

## First use

Quit noTunes Local before enabling Tystnad. Tystnad pauses its own launch handling while the older utility runs.

1. Click the waveform in the menu bar.
2. Choose **Enable Blocking**.
3. Confirm that you want Tystnad to request a normal quit on each new Music launch.

| State | What happens when Music launches |
| --- | --- |
| Blocking active | Tystnad asks the new Music process to quit. |
| Next launch allowed | Tystnad leaves this new process alone and automatically reactivates blocking. |
| Blocking paused | Music opens normally until you enable blocking again. |

**Allow Next Launch** applies once per new process. A system launch can use that allowance. Choose **Cancel Allowance** if you change your mind. Restarting Tystnad clears the one-time exception. The menu shows an exclamation mark if a quit request fails or Music stays open.

Choose **Hide Menu Bar Icon** to keep Tystnad running without its icon. Open the app again from Finder or Spotlight to show the menu. Choose the command again to bring the icon back.

## Access and limits

Tystnad uses workspace launch and termination notifications. It does not intercept media keys or distinguish a deliberate launch from an automatic launch. A session that was already running when you started Tystnad stays open. Tystnad never force-quits Music and does not launch a replacement app. Music may appear briefly or ask for confirmation before quitting.

The app stores the blocking and icon preferences locally. It does not require Accessibility or screen capture. It targets Music on macOS and excludes legacy iTunes. The tests exercise the launch policy with synthetic process identifiers. They never start or quit Music.

## Updates and removal

Choose **Open at Login** if you want the app to start when you sign in. The app has no automatic updater, telemetry, account or network service.

To update, run `git pull --ff-only` and `./build.sh --install` again. macOS may ask you to grant permissions again after a locally signed rebuild.

1. Turn off **Open at Login**.
2. Quit Tystnad.
3. Move the app to the Trash.

## Development

Run `swift test` for the tests and `./build.sh` to build `build/Tystnad.app` without installing it. See [security and privacy](SECURITY.md) before you report a problem.

## License

See the [MIT license](LICENSE) and [third-party notices](THIRD_PARTY_NOTICES.md). The build copies both files into the app bundle.
