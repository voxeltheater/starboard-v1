# Starboard

Starboard V1 boards drive LED stars from DMX. This repo has their firmware and
**Starboard Updater**, a Mac App for easy bulk updating.

**[Download Starboard Updater](https://github.com/voxeltheater/starboard-v1/releases/latest/download/Starboard-Updater.zip)**
(macOS 14 or later, Apple silicon or Intel). Requires an internet connection to download the firmware.
download the firmware. The current firmware is **1.3.1**.

## How a board works

- A board receives DMX and drives one star per output. Channel 1 is the star
  nearest the board. A board takes up all of its DMX channels, even if some of
  its outputs are not used.
- The knobs set the board number, which sets its first DMX channel. The
  firmware type sets the channel spacing.
- **A board with the wrong type of firmware listens to the wrong channels.** Its
  dropper may light only partially, or light when a different dropper is
  selected.
- Channel 512 of each universe sets overall brightness. Channel 511 selects test
  modes and should stay at 0.
- If DMX stops, the stars stay at their last levels.

| Board | Outputs | Channels used | First channel |
|---|---|---|---|
| MONO12 | 12 | 12 | board number × 12 + 1 |
| MONO20 | 20 | 20 | board number × 20 + 1 |
| RGB12 | 12 RGB | 36 | knob × 33 + 1 |

## Setting the knobs

The knobs are marked 0–9, then A–F.

**MONO12 and MONO20** have two knobs. Board number = top knob × 10 + bottom knob,
and the first board on a universe is 0. **Use only 0–9 to set a board number.**
Setting the top knob to F turns on test mode, which lights every star at full,
even without DMX.

**RGB12** has one knob. Use 0–9, then A–E for 10–14. F is a test mode. Boards on
neighboring settings overlap by 3 channels, so the 12th output of one board
shares channels with the first output of the next.

If different board types share a universe, check that their channels do not
overlap. The Starfield app shows the knob settings for each board.

<details>
<summary><b>Every knob setting for MONO12 and MONO20</b></summary>

| Board number | Top knob | Bottom knob | MONO12 channels | MONO20 channels |
|---|---|---|---|---|
| 0 | 0 | 0 | 1–12 | 1–20 |
| 1 | 0 | 1 | 13–24 | 21–40 |
| 2 | 0 | 2 | 25–36 | 41–60 |
| 3 | 0 | 3 | 37–48 | 61–80 |
| 4 | 0 | 4 | 49–60 | 81–100 |
| 5 | 0 | 5 | 61–72 | 101–120 |
| 6 | 0 | 6 | 73–84 | 121–140 |
| 7 | 0 | 7 | 85–96 | 141–160 |
| 8 | 0 | 8 | 97–108 | 161–180 |
| 9 | 0 | 9 | 109–120 | 181–200 |
| 10 | 1 | 0 | 121–132 | 201–220 |
| 11 | 1 | 1 | 133–144 | 221–240 |
| 12 | 1 | 2 | 145–156 | 241–260 |
| 13 | 1 | 3 | 157–168 | 261–280 |
| 14 | 1 | 4 | 169–180 | 281–300 |
| 15 | 1 | 5 | 181–192 | 301–320 |
| 16 | 1 | 6 | 193–204 | 321–340 |
| 17 | 1 | 7 | 205–216 | 341–360 |
| 18 | 1 | 8 | 217–228 | 361–380 |
| 19 | 1 | 9 | 229–240 | 381–400 |
| 20 | 2 | 0 | 241–252 | 401–420 |
| 21 | 2 | 1 | 253–264 | 421–440 |
| 22 | 2 | 2 | 265–276 | 441–460 |
| 23 | 2 | 3 | 277–288 | 461–480 |
| 24 | 2 | 4 | 289–300 | 481–500 |
| 25 | 2 | 5 | 301–312 | Not valid |
| 26 | 2 | 6 | 313–324 | Not valid |
| 27 | 2 | 7 | 325–336 | Not valid |
| 28 | 2 | 8 | 337–348 | Not valid |
| 29 | 2 | 9 | 349–360 | Not valid |
| 30 | 3 | 0 | 361–372 | Not valid |
| 31 | 3 | 1 | 373–384 | Not valid |
| 32 | 3 | 2 | 385–396 | Not valid |
| 33 | 3 | 3 | 397–408 | Not valid |
| 34 | 3 | 4 | 409–420 | Not valid |
| 35 | 3 | 5 | 421–432 | Not valid |
| 36 | 3 | 6 | 433–444 | Not valid |
| 37 | 3 | 7 | 445–456 | Not valid |
| 38 | 3 | 8 | 457–468 | Not valid |
| 39 | 3 | 9 | 469–480 | Not valid |
| 40 | 4 | 0 | 481–492 | Not valid |
| 41 | 4 | 1 | 493–504 | Not valid |

</details>

## Updating over Art-Net or sACN

The steps are the same for every board type. Update one type at a time. Boards
need firmware 1.3 or later; for older boards, see
[Updating over USB](#updating-over-usb).

1. Turn off every other DMX, Art-Net and sACN source.
2. In Starboard Updater, open the DMX tab. Pick the board type and firmware, and
   enter one universe.
3. Click **Send Update**. This updates boards that already have the correct type
   of firmware.
4. If any mono boards have the wrong type of firmware, tick **Force update** and
   click **Convert Boards**. **First disconnect all boards of the other mono
   type, or do not enter their universes.** Force update would change them to the
   type you selected.
5. Turn the DMX source back on and test one board at a time.

Check one universe before updating the rest. "Done" means the app finished
sending. Boards can't report back, so check the result on the boards.

## Updating over USB

Boards on firmware 1.2 cannot update over Art-Net. Each one needs one USB update,
and after that it updates over Art-Net like the others.

| Board | Effect of firmware 1.2 | Update |
|---|---|---|
| MONO12 | Some boards listen to the wrong channels, light stars in the wrong order, or ignore board numbers above 24 | Required |
| MONO20 | The green light sometimes flashes briefly, at minimum brightness, when nothing is wrong. The stars are not affected | Optional |

1. In Starboard Updater, open the USB tab. Pick the board type and firmware, and
   press **Start Flashing**.
2. With the board's power off, connect USB, then turn the power on.
3. Wait for the ✅, then disconnect the board and connect the next one.
4. Check the knobs and test the board.

**If the app does not detect a board,** leave it connected by USB with Start
Flashing on. Hold both buttons on the board for a few seconds, then release. The
app should then start installing the firmware.

Connect only boards of the selected type. The app cannot detect the type of a
board on 1.2, so it installs whichever type is selected. Press Stop before
changing to another type. If the app refuses a board because it reports the wrong
type, press Stop, tick **Force flash** and start again.

## The green light

To find out which firmware a board has, turn its power off and on, and count how
many times the green light flashes.

| Flashes at power-up | Meaning |
|---|---|
| 4 | Firmware 1.3 or later, with DMX connected: can update over Art-Net |
| 2 | Firmware 1.3 or later, with no DMX connected: can update over Art-Net |
| 3 | Firmware 1.2: needs USB |
| None seen | Check power, then try USB |

When an Art-Net update finishes installing, the board restarts and the green
light repeats its power-up flashes.

## More

[TECHNICAL.md](TECHNICAL.md) covers the app's settings, the update process, all
control channels, firmware releases, tests and the repo layout.
