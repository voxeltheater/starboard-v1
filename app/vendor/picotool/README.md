# picotool

Universal (Apple silicon and Intel) `picotool` 2.0.0 and the `libusb` it uses.
Starboard Updater bundles them to flash boards over USB.

They are the unmodified macOS builds from
[pico-quick-toolchain 5.0.0](https://github.com/earlephilhower/pico-quick-toolchain/releases/tag/5.0.0),
the same ones PlatformIO installs, joined with `lipo`:

| Download | SHA-256 |
|---|---|
| `aarch64-apple-darwin20.4.picotool-6f6458d.260719.tar.gz` | `ca419e1c3cbfcbbf3b75580a6286a9a3799a4003a8900f143182fe68dae514e7` |
| `x86_64-apple-darwin20.4.picotool-6f6458d.260719.tar.gz` | `1d0213938d07118954f85a9b728f541b3b873e18a108c4d638f203137ba7d45e` |

[picotool](https://github.com/raspberrypi/picotool) is BSD-3-Clause.
[libusb](https://github.com/libusb/libusb) is LGPL-2.1 and is used as a
separate, unmodified library. Both licenses are in this folder and in the app.
