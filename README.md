# Garmin Mic Indicator Grid

A tiny Connect IQ watch app for one question: **where does the watch draw its own microphone sign while an app
records?** The sign belongs to the watch's firmware - it is not in the Connect IQ API, not in the device
profiles and not shown in the simulator, and it may sit in a different place on every watch. App developers
need to know where it is, so their screens do not put anything under it.

The app opens the microphone (so the watch shows its sign) and draws a grid. One photo of the screen tells where
the sign sits, in percent of the screen.

## What it does

- **The grid screen** (it opens on this one): lines every 5 % of the screen width and height, every 10 %
  stronger and labelled 20, 40, 60, 80 on the axes through the centre - the 10 % band at the edge, where system signs
  sit, has no text; on a round screen also circles every 10 % of the radius. A light grid on black. Nothing else
  is drawn, so nothing covers the sign or looks like it.
- **The data screen** (**UP** / **DOWN** or a swipe): the watch this build is for, the screen size and shape,
  the firmware version (the sign is the firmware's), whether the microphone is on, whether the watch has an LTE
  module and its state, and whether the phone is connected - all read from the watch's settings, no permission
  needed.
- **BACK** closes the app and the microphone.

## What it does not do

The audio is dropped as it comes - nothing is kept, and nothing can leave the watch: the app's only
permission is the microphone (`AudioInput` in `manifest.xml`), without `Communications`. No settings, no
storage, no sound.

## Helping: one photo per watch

1. Copy `micgrid-<device id>.prg` (built for your watch model) to the `GARMIN/APPS` folder of the watch over USB - on
   Windows the watch shows as a drive, on a Mac use [OpenMTP](https://openmtp.ganeshrvel.com). Unplug the watch:
   it installs the app, and the file leaves `GARMIN/APPS`.
2. Open **Mic Indicator Grid** from the watch's app list and allow the microphone if the watch asks.
3. On the grid, wait for the watch's microphone sign.
4. Take a photo of the whole screen, straight on. Press DOWN and take a photo of the data screen.
5. Press BACK to leave the app (the microphone goes off with it).
6. Open an issue on this repository with both photos - or a pull request adding your watch to the *Results*
   table.
7. Remove the app on the watch (the file is no longer in `GARMIN/APPS`): in the app list (START from the watch
   face) highlight **Mic Indicator Grid**, hold UP and choose **Remove from device** (checked on a fēnix 8).

## Building

The [Connect IQ SDK](https://developer.garmin.com/connect-iq/sdk/) with the device's profile installed, and a
developer key (`CIQ_KEY`, default `~/.connectiq/developer_key.der`):

```sh
tools/build.sh run fenix9pro51mm      # in the simulator (it does not show the sign)
tools/build.sh device fenix9pro51mm   # bin/device/micgrid-fenix9pro51mm.prg for the watch
```

To build for another watch, add its device id to `manifest.xml` (`iq:products`) and its name in
`resources-<device id>/strings/strings.xml` (`Watch`). The launcher icon comes from
`tools/icon.py SIZE OUT.png` (the size is the device profile's `launcherIcon`).

## Results

| Watch (device id) | Firmware | Screen | Microphone sign (percent of the screen) |
|---|---|---|---|
| fēnix 8 Solar 51mm (`fenix8solar51mm`) | 24.20 | 280×280 MIP, round | top centre: x 47.5-52.5, y 4-10 (its base on the 10 % line) |

## Licence

Apache-2.0 - see [LICENSE](LICENSE). Not affiliated with or endorsed by Garmin.
