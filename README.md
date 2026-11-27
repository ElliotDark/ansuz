<p align="center">
  <img src="docs/icon.png" width="128" alt="App icon: the rune Ansuz inside a color ring">
</p>

<h1 align="center">QuadCast for macOS</h1>

<p align="center">
  RGB lighting, gain and mute for the HyperX QuadCast S, natively on the Mac.<br>
  Swift only. No third-party dependencies, no kernel extension, no root.
</p>

<p align="center">
  <a href="https://github.com/ElliotDark/ansuz/actions/workflows/ci.yml"><img src="https://github.com/ElliotDark/ansuz/actions/workflows/ci.yml/badge.svg" alt="CI status"></a>
  <img src="https://img.shields.io/badge/macOS-13%2B-black?logo=apple" alt="macOS 13 or later">
  <img src="https://img.shields.io/badge/Swift-native-F05138?logo=swift&logoColor=white" alt="Written in Swift">
</p>

<p align="center">
  <img src="docs/panel.png" width="320" alt="The menu bar panel: top and bottom zones, a round color palette inside a ring of runes, effects, brightness and microphone controls">
</p>

HyperX ships its control software for Windows only. This project gives the same
everyday controls to macOS, as a menu bar app and a command line tool.

## Features

- **Round color palette** with separate top and bottom zones, or both bound together.
- **Live autosave.** The mic follows while you drag. About a second after you stop,
  the lighting is stored in the mic's own memory, so it stays with no software running.
- **Effects:** solid, blink, breathe, cycle and wave, with speed and brightness.
- **Microphone** gain and mute through CoreAudio.
- **Start at login**, a template menu bar icon that shows mute, and a rune-themed interface.
- **`qcs`**, a command line tool for scripting.

## Compatibility

| Item | Status |
|---|---|
| HyperX QuadCast S, lighting ID `03f0:028c` | Tested on Apple silicon |
| Lighting ID `03f0:098c` | Recognized, untested |
| Intel Macs | Builds, untested |
| Other QuadCast models | Not supported |

The touch sensor on top of the mic mutes inside the hardware. The app's mute is the
separate macOS one and does not reflect the sensor.

## Install

Download `QuadCast-macOS.zip` from the
[latest release](https://github.com/ElliotDark/ansuz/releases/latest), unzip it and
move `QuadCast.app` to Applications. Releases are not notarized by Apple, so macOS blocks
the first launch. To allow it, open **System Settings → Privacy & Security** and choose
**Open Anyway**.

Or build it yourself (developed with Xcode 27.2):

```sh
./scripts/build-app.sh --install
open /Applications/QuadCast.app
```

## Using the app

Click the rune **ᚨ** (Ansuz, breath and speech) in the menu bar.

| Control | Action |
|---|---|
| **Crown / Root** | Choose the top or bottom zone |
| **Bound** | Give both zones one color |
| **Douse / Kindle** | Turn the lights off or on |
| **Wake with the Mac** | Start at login |
| **ᚠᚨᚱᛖ →** | Quit, saving any pending change first |

Login can also be set from a terminal:

```sh
/Applications/QuadCast.app/Contents/MacOS/QuadCast --login on|off|status
```

## Command line

```sh
swift build -c release
.build/release/qcs help
```

```sh
qcs color red blue --live 5     # preview for five seconds, nothing stored
qcs color purple                # store on the mic
qcs breathe cyan --speed slow
qcs wave --brightness 60
qcs off
qcs gain 70
qcs mute toggle
qcs color red --dry-run         # print the USB reports without a mic
```

## How it works

The mic appears as two USB devices: one for audio and one for lighting. macOS binds no
driver to interface 0 of the lighting device, so the app opens it directly with Apple's
`IOUSBHost` framework.

Each message is a 64-byte HID feature report, sent as a `SET_REPORT` control request
(`bmRequestType 0x21`, `bRequest 0x09`, `wValue 0x0300`, `wIndex 0`).

| Purpose | Bytes |
|---|---|
| Colors, up to 8 frames | `81 RR GG BB` (top) `81 RR GG BB` (bottom), repeated |
| Show now | `04 F2`, byte 8 = `01` |
| Begin save | `04 53`, byte 7 = number of color reports |
| Between save steps | `04 02` |
| Finish data | `04 23`, byte 7 = `01` |
| Trailer | byte 0 = `08`, byte 59 = `28`, byte 60 = frame count, bytes 62–63 = `AA 55` |

A live frame is a color report followed by *show now*, repeated at least every 50 ms.
Saving sends: begin, color reports, `04 02`, `04 23`, trailer, `04 02`, then the first
frame live. Reports are spaced 15 ms apart. An animation holds at most 255 frames.

Autosave waits for the end of a gesture so that the mic's memory is not rewritten for
every pixel of a drag.

The app is not sandboxed: in testing, the App Sandbox refused to open the lighting
interface even with the USB entitlement.

## Project layout

```
Sources/QuadCastKit    protocol, colors, effects, USB and audio access
Sources/QuadCastMenu   menu bar app (App, Model, Views, Style)
Sources/qcs            command line tool
Tests/QuadCastKitTests protocol, color and effect tests
scripts                app bundle and icon builders
```

## Development

```sh
swift test
./scripts/build-app.sh --universal   # Apple silicon and Intel
./scripts/make-icon.sh               # redraw the app icon
```

GitHub Actions tests and packages every push and pull request. Pushing a `v1.2.3` tag
publishes a release with the zipped app and its checksum. The tests need no microphone.

## Acknowledgements

The USB protocol was learned from [CastGlow](https://github.com/chattydogmagazine/castglow),
which also shaped the color names and effect behavior here. CastGlow is licensed under
[PolyForm Noncommercial 1.0.0](https://polyformproject.org/licenses/noncommercial/1.0.0).

## License

[PolyForm Noncommercial 1.0.0](LICENSE.md): free to use, change and share for
noncommercial purposes. Commercial use is not permitted.

## Disclaimer

An independent, unofficial project, not affiliated with or endorsed by HP Inc. or HyperX.
*HyperX* and *QuadCast* are trademarks of their owner and are used only to name the
compatible hardware. The software is provided as is; use it at your own risk.
