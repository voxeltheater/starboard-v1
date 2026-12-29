# Starboard firmware

Firmware for the Starboard V1 LED driver boards (RP2040 with TLC59711 LED
drivers, fed over DMX), and **Starboard Updater**, the Mac app that installs
it. This repo is named for the **V1 hardware**; the current firmware is
**1.3**.

## What's new in 1.3

- **Quiet debug LED.** The green LED double-flashes at power-up, double-flashes
  again the first time DMX arrives, and then stays dark until the next power
  cycle. Faults are reported over USB serial only.
- **Firmware updates over DMX.** Update every board in the rig at once,
  through your existing Art-Net or sACN nodes.
- **Starboard Updater app.** Flash boards over USB as you plug them in, or
  update the whole rig over DMX, from one window.
- **Firmware versions.** Boards report which release they run, such as
  `v1.3`.
- **All red / all green / all blue test looks** on RGB12 boards (channel 511).
- **MONO12 addressing fix.** Drops 25–41 now work; before, they all landed on
  drop 24.
- **New core.** 1.3 moved from the Arduino mbed core to
  [arduino-pico](https://github.com/earlephilhower/arduino-pico), which
  provides the safe update bootloader. **Boards on pre-1.3 firmware can't take
  DMX updates.** Each one needs a single USB flash first; after that, every
  update can go over DMX.

## Starboard Updater (the app)

**[Download Starboard Updater](https://github.com/voxeltheater/starboard-v1/releases/latest/download/Starboard-Updater.zip)**,
unzip it, and move it to Applications. It runs on Apple silicon and Intel Macs
with macOS 14 or later, and needs nothing else installed. To build it yourself,
see [Building the app](#building-the-app).

At the top of the window, pick the **board type** and the **firmware**. The
firmware list is the releases published on GitHub (see
[Firmware releases](#firmware-releases)). The app checks for new ones when it
opens and when you press ↻, and keeps a copy of each, so it works offline on
the lighting network once it has checked while online. The newest full release
is chosen by default; **Other build…** takes a `.pio/build/…` folder or a
`.uf2` for testing a development build. Both tabs use what's picked here.

### USB tab

Press **Start Flashing** and plug boards in one at a time. Each board is
checked, flashed, verified and announced with a sound:

| Line | Meaning |
|---|---|
| ✅ | Flashed and verified running the new firmware. Unplug it. |
| 👍 | Already on this firmware. Nothing to do. |
| 🚫 | Refused: the board is a different type. Pick its type above. |
| ❌ / ⚠️ | Something failed. The message says what to try. |

Things to know:

- **Pre-1.3 boards: plug USB in before powering the board**, or power-cycle it
  after plugging in. A powered pre-1.3 board doesn't show up on the Mac until
  it restarts.
- **Keep board types in separate batches.** Pre-1.3 and blank boards can't
  report their type, so they get whichever type is picked. Boards on 1.3 or
  later are type-checked and refused if they don't match.
- **A board with the wrong type of firmware** (say, a MONO20 board running
  MONO12 firmware) is refused too. Pick its real type, turn on **Force
  flash** to skip the type check, and start flashing. The switch turns itself
  off when you stop.
- **macOS asks "Allow accessory to connect?"** for each new board, because a
  freshly flashed board shows up as a new USB device. Click Allow, or stop the
  prompts in System Settings › Privacy & Security › Allow accessories to
  connect › **Automatically When Unlocked**.
- **Close anything holding the board's serial port**, such as a serial
  monitor.

### DMX tab

This updates every board of the picked type on the given universes at once.
Updating ~100 boards on 32 universes takes about 30 seconds. Boards hold their
current look while the data plays. Each board then installs the update,
double-flashes and comes back on its own.

The settings default to this rig: Art-Net, nodes named `STARNET…`, universes
`40-71` numbered as on the console. The app remembers whatever you change.

1. **Turn off the console and every other DMX source on those universes.** A
   second source merges into the update data and corrupts it. Boards then
   never complete the image, so they just stay on their current firmware.
2. **Send from:** pick this Mac's address on the lighting network
   (`192.168.5.x` here).
3. **Check Nodes** finds the nodes and lists which one gets each universe,
   along with any node reporting a merge. It sends no DMX.
4. **Send Update…** asks you to confirm other sources are off, then sends.
   Run each board type as its own send.

How it works:

- **Node discovery.** Nodes are found by name with ArtPoll, and each universe
  goes only to the node that outputs it. The app keeps polling until every
  universe's node has answered, which can take a few seconds over Wi-Fi.
- **Universe numbering.** These nodes put sACN universe N on Art-Net universe
  N − 1. With "Numbered as on the console" ticked, you type the console's
  numbers and the app translates.
- **Merge check.** The app refuses to start if a node reports merging another
  source, and checks again a few seconds into the send. It has caught live
  merges on this rig but once missed one, so still turn other sources off.
- **sACN** works too: it multicasts at priority 200.

Safety:

- **Nothing is written to flash until a board has the whole image.** The
  image's checksum must match, and it must be built for that board type.
- **Power loss during a download** is harmless. The board keeps its current
  firmware.
- **Mono boards given the wrong firmware** (say, MONO12 boards running MONO20
  firmware) ignore updates for their real type. Pick their real type and turn
  on **Force update** to convert them all at once. It converts every board
  running the other type's firmware on those universes, so first disconnect any
  boards that really are that type. It turns itself off after each send.
- **Power loss during the few seconds of install** is handled by the
  arduino-pico bootloader, which finishes the copy on the next boot.
- **Boards skip an image they're already running,** so repeating a send is
  safe.
- **If a board didn't update,** check for a second source on its universe.
  Then send again, or flash that board over USB.

## Firmware releases

Releases are published on GitHub, at
[voxeltheater/starboard-v1/releases](https://github.com/voxeltheater/starboard-v1/releases).
Each one has a `.uf2` (USB) and a `.bin` (DMX) for every board type, named
like `starboard-1.3-rgb12.uf2`. The app downloads them; nothing is bundled,
so publishing a release doesn't need a new app build.

To publish one (needs the [GitHub CLI](https://cli.github.com), logged in with
write access to the repo):

1. Make and test your firmware changes. Use `pio run -e rgb12`, and the app's
   **Other build…** pointed at `.pio/build/rgb12`.
2. Bump `FIRMWARE_VERSION` in `src/main.cpp`, for example to `"1.3.1"` or
   `"1.4"`. Commit and push.
3. Run `sh tools/release.sh`. It builds all three board types, stages them in
   `.release/<version>/`, and publishes them as release `v<version>`.
   Add `--prerelease` to publish a test build: the app lists it as
   "(pre-release)" but never picks it by default.
4. Press ↻ in the app.

**v1.2** is the firmware from before 1.3 (the Arduino mbed core), published
for rolling back. The app lists it as "pre-1.3, USB only": it can't go out
over DMX, and since old firmware can't report what it runs, every board
plugged in gets flashed and a flash counts as done when the board's USB port
comes back. A board rolled back to it needs a USB flash to return to 1.3.

The build platform, arduino-pico core and libraries are pinned in
`platformio.ini`. Change them only on purpose, and test a USB flash and a DMX
update on a bench board first: a different core rewrites the boot stage
during a DMX update. Never change `filesystem_size` in a release that goes out
over DMX.

The script refuses to republish an existing version, to build from
uncommitted changes, or to publish a commit that isn't on GitHub. Boards and
the app identify a release by its version, so the files behind a version
never change. **To withdraw a bad release, delete it on GitHub**; each app
removes it on its next check. The app also checks every download against
GitHub's checksum, and every file must carry the right board type and
version.

Boards report `SBFWID:<type>:<build time>:<version>`, where type 0 = RGB12,
1 = MONO20 and 2 = MONO12. Send `?` over USB serial at 115200 baud to get it.

## Building the app

Open `app/StarboardUpdater.xcodeproj` in Xcode and press Run. Outside The Voxel
LLC's team (98WVU7KCBB), pick your own team under Signing & Capabilities first,
or build from the command line without one:

```sh
cd app && xcodebuild -scheme StarboardUpdater -configuration Release -derivedDataPath build \
  CODE_SIGN_STYLE=Manual CODE_SIGN_IDENTITY=- DEVELOPMENT_TEAM= build
open "build/Build/Products/Release/Starboard Updater.app"
```

`picotool`, which does the USB flashing, is included in `app/vendor/picotool`.

To publish a new version of the app:

1. Bump `MARKETING_VERSION` in `app/project.yml`, run `cd app && xcodegen`,
   then commit and push.
2. Run `sh tools/release-app.sh`. It builds the app, signs it as The Voxel LLC,
   has Apple notarize it, and publishes it as release `app-v<version>`, marked
   Latest so the download link above always gets the newest one.

The script needs the GitHub CLI, Xcode signed in to The Voxel LLC's team, and a
`Voxel-Notary` notarytool profile (the script says how to make one).

## Boards and DMX

| Board | Build | DMX footprint, start address |
|---|---|---|
| RGB12 | `pio run -e rgb12` (the default) | 36 ch, starts at 33 × dial + 1 |
| MONO12 | `pio run -e mono12` | 12 ch, starts at 12 × drop + 1 (drops 0–41) |
| MONO20 | `pio run -e mono20` | 20 ch, starts at 20 × drop + 1 (drops 0–24) |

Dial notes:

- **Mono boards:** drop = dial 1 × 10 + dial 2.
- **Test patterns from the dials:** RGB12 dial 15 or mono dial 1 = 15.

The last five channels of each universe are control channels:

| Channel | Purpose |
|---|---|
| 508 / 509 / 510 | Red / green / blue scale |
| 511 | Mode (table below) |
| 512 | Brightness |

Channel 511 modes:

| Value | Look |
|---|---|
| 0 | Normal show |
| 10 | Monochrome |
| 20–34 | Index test |
| 40–54 | Solo RGB test |
| 60–74 | All-RGB test |
| 80–94 | White test |
| 100–114 | All red (RGB12) |
| 120–134 | All green (RGB12) |
| 140–154 | All blue (RGB12) |

Each board also reports on USB serial at 115200 baud:

- its firmware ID at boot;
- DMX faults;
- update download progress;
- a periodic line of the LED values for its address.

## Tests

- `sh test/host/run.sh`: the update protocol, round-tripped through the Python
  sender and the board's receiver code. No hardware needed.
- `sh test/app/run.sh`: checks the app's engine against the Python sender.
  Update frames and sACN/Art-Net packets must be byte-for-byte identical, and
  the app's gzip must unpack exactly.

## Repo layout

| Path | Contents |
|---|---|
| `src/main.cpp` | Firmware: DMX input, LED output, test patterns, debug LED |
| `src/dmx_update.*` | Board side of DMX firmware updates |
| `app/` | Starboard Updater (SwiftUI). `Engine/` has no UI code; `project.yml` regenerates the Xcode project with XcodeGen; `make_icon.swift` redraws the app icon |
| `app/vendor/picotool/` | Universal `picotool` and `libusb`, bundled into the app |
| `tools/release.sh` | Builds and publishes a firmware release on GitHub |
| `tools/release-app.sh` | Builds, signs, notarizes and publishes Starboard Updater |
| `tools/dmx_update.py` | Command-line DMX updater; the reference the app is tested against |
| `lib/Adafruit_TLC59711/` | Vendored TLC59711 library with an arduino-pico fix (see its `STARBOARD.md`) |
| `test/` | Host tests (above) |
| `platformio.ini` | Build settings, one env per board type |
