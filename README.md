<p align="center"><img src="docs/icon.png" width="120" height="120" alt="Tonvakt app icon"></p>

# Tonvakt

Keep Music from staying open when a media key or headset launches it. Allow one launch when you want to listen.

**macOS 14+ · English and Swedish · No third-party packages · MIT**

## Build from source

Use a Mac with full Xcode 26 or newer for Icon Composer support. The build targets the architecture of the local Mac. The local development build uses an ad hoc signature.

1. Open a terminal in this project folder.
2. Run the tests and build.

   ```sh
   swift test
   ./build.sh
   ```

3. Copy `build/Tonvakt.app` to Applications.
4. Open the app. It runs in the menu bar without a Dock icon.

## First use

Quit noTunes Local before enabling Tonvakt. Tonvakt pauses its own launch handling while the older utility runs.

1. Click the waveform in the menu bar.
2. Choose **Enable Blocking**.
3. Confirm that you want Tonvakt to request a normal quit on each new Music launch.

| State | What happens when Music launches |
| --- | --- |
| Blocking active | Tonvakt asks the new Music process to quit. |
| Next launch allowed | Tonvakt leaves this new process alone and automatically reactivates blocking. |
| Blocking paused | Music opens normally until you enable blocking again. |

**Allow Next Launch** applies once per new process. A system launch can use that allowance. Choose **Cancel Allowance** if you change your mind. Restarting Tonvakt clears the one-time exception. The menu shows an exclamation mark if a quit request fails or Music stays open.

## Access and limits

Tonvakt uses workspace launch and termination notifications. It does not intercept media keys or distinguish a deliberate launch from an automatic launch. A session that was already running when you started Tonvakt stays open. Tonvakt never force-quits Music and does not launch a replacement app. Music may appear briefly or ask for confirmation before quitting.

The app stores the blocking preference locally. It does not require Accessibility or screen capture. It targets Music on macOS and excludes legacy iTunes. The tests exercise the launch policy with synthetic process identifiers. They never start or quit Music.

## Updates and removal

Choose **Open at Login** if you want the app to start when you sign in. The app has no automatic updater, telemetry, account or network service.

To update, quit the app, build a new copy and replace the old one. macOS may ask you to grant permissions again after a locally signed rebuild.

1. Turn off **Open at Login**.
2. Quit Tonvakt.
3. Move the app to the Trash.

## License

See the [MIT license](LICENSE) and [third-party notices](THIRD_PARTY_NOTICES.md). The build copies both files into the app bundle.
