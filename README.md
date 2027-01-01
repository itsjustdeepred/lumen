# Lumen

A Home screen for Samsung TVs running [Vetro](https://github.com/andrearicci93/vetro). Press the Home key and you get a
large clock, the weather, a few values from Home Assistant, then your apps and inputs over a wallpaper that changes
with the time of day.

It takes the best of two Home screens made for LG webOS TVs, with thanks to both:
[Glasshouse](https://github.com/rorygallagher2024/glasshouse) for the Glass look (the large clock and weather, the
frosted glass, the layout, its sizes and typefaces) and [Hearth](https://github.com/rudra-avatar/Hearth) for the Minimal
look (a small clock, one calm row of square tiles along the bottom, only the clock at rest) and for one of the wallpaper
sets. Lumen is its own code, written for Samsung's Tizen and for Vetro: no code from either is copied into it,
they were the models.

Lumen was called Vetro Home up to 0.6.0. It was renamed at the request of Vetro's maintainer, so that it is not
taken for part of Vetro: it is a separate project by a separate author, and questions about it belong in this
repository's issues, not in Vetro's.

![The Home in the afternoon](docs/screenshots/home.png)

![Inputs, in the evening](docs/screenshots/inputs.png)

The screenshots come from the local preview (`dev/`), with made-up apps, devices and values; the Glass ones over a drawn
wallpaper, the Minimal ones over the Hearth set.

## What it shows

At the top, the clock and the date, the weather, and up to four values from Home Assistant, each with an icon and a
label: power from the solar panels, a battery, an outdoor temperature, whether the internet is on its backup line.

Under them come the rows. The apps are the app row of Samsung's Home, in your order, as Vetro's launcher reads it;
an All apps tile opens every installed app, a gear tile the quick settings, a TV tile live TV and an Audio tile the
sound output (the last two can be turned off in the settings). Hold OK on a tile to move it along the row or take it off Home (the All apps tile always stays;
Settings and Samsung's own Home can come back from All apps).

Two looks, chosen in the settings (on the TV or in Vetro). **Glass**: a large clock and weather, frosted tiles, the rows
in the middle. **Minimal**, after the calm home screen of [Hearth](https://github.com/rudra-avatar/Hearth) for LG TVs: a
small clock with the date and one weather line, the Home Assistant values small in the corner, and one row of square
tiles along the bottom with the inputs at its end (the Home cards, when shown, sit just above it). At rest the row goes
and only the clock stays, in the middle. Everything else works the same in both: All apps, quick settings, the Audio
tile, moving and removing tiles, adjusting a card.

![Minimal, in the afternoon](docs/screenshots/minimal.png)

![Minimal with the Home cards, in the evening](docs/screenshots/minimal-cards.png)

![Minimal at rest, at night: only the clock](docs/screenshots/minimal-rest.png)

The Audio tile shows where the sound goes and switches it with one OK: TV speakers, a soundbar or receiver on HDMI (ARC),
TV + soundbar together, optical and TV + optical (on TVs with an optical port), and the Bluetooth speakers and headphones
paired with the TV (one that is not connected is connected first). It makes the same call Samsung's own Sound output
list makes.

![The Audio tile's sound outputs](docs/screenshots/audio.png)

All apps starts from the list Vetro's launcher keeps and checks it against what is on the TV now: an app installed
since then is there without setting the launcher up again, and one that was uninstalled is gone. Samsung's own store
is listed too, as Samsung Apps, next to TV-Store, so apps can be installed from either. Hold OK on an app to add it to
Home or to uninstall it, when the TV lets that package go (a second OK confirms). The inputs are Live TV and the HDMI ports, with the
name each device gives itself over HDMI-CEC and an icon for its kind (streaming box, games console, sound bar, disc
player, computer); empty ports can be left out. A third row of Home Assistant cards is off unless you want it: lights,
switches, covers, climate, fans, scenes and scripts, where OK switches a card and holding OK adjusts it with left/right
or CH −/+.

![Home Assistant cards, at night](docs/screenshots/cards.png)

![All apps](docs/screenshots/all-apps.png)

The wallpaper has four pictures, for morning, afternoon, evening and night: a set from
[glasshouse-wallpapers](https://github.com/rorygallagher2024/glasshouse-wallpapers), your own pictures, or none. A
darkening setting and a soft shade keep the text readable. After a few minutes without the remote, only the clock stays.

The Home follows the TV's language: English, Italian, Spanish, French, Portuguese or German (English for any other).

## Settings

Everything is set from Vetro's dashboard, in the **Home** tab under Vetro Shards. Changes are saved as you make them
and the TV shows them within a minute. The quick things also have a panel on the TV itself (the gear tile): wallpaper,
drift, fade, darkening, weather source and units, names under icons, the inputs and cards rows, and the minutes before
the Home dims. The Home Assistant address and token, the place and the entities stay on Vetro's page.

![Quick settings on the TV](docs/screenshots/quick-settings.png)

![The settings page](docs/screenshots/settings.png)

![Style, rows and tiles on the settings page](docs/screenshots/settings-style.png)

The weather comes from [Open-Meteo](https://open-meteo.com/) for a place you search by name (no account or key), or
from a weather entity in Home Assistant. Home Assistant is optional: without it the Home shows the clock, the weather,
apps and inputs. With it, you pick values and cards from a searchable list that shows each entity's current state.

## Install

You need a Samsung TV with Vetro. Lumen was tested with Vetro 0.7.3 on Tizen 9.0.

1. Install the Shard. In Vetro's dashboard, Vetro Shards → Load plugin catalog → Lumen, then switch it on.
   Or install `lumen-<version>.vplugin` from the [releases](https://github.com/itsjustdeepred/lumen/releases)
   (Developer mode in Vetro Shards).
2. Install the TV app. Lumen is in the [Apps2Samsung](https://github.com/Apps2Samsung/Apps2Samsung) catalog, under
   Home screens & ambient: install it from Apps2Samsung on your computer or phone, or from
   [TV-Store](https://github.com/Apps2Samsung/TV-Store) on the TV itself. Or download `Lumen.wgt` from the releases and
   install it with any tool that signs and installs a `.wgt`. It is a page of a few lines that waits for the Shard and
   opens the Home; it never needs to be installed again when the Home changes.
3. Make it the Home. In Vetro's dashboard, open Launcher, turn on Custom launcher and choose Lumen as its app. The Home key now opens it.
4. Set it up. Open the Home tab under Vetro Shards: choose the place for the weather, connect Home Assistant if
   you use it, and pick a wallpaper.

If the Home key shows a house and the line "Lumen is not answering yet", the Shard is switched off.

## What it does on the TV

The Shard serves the Home on port 8131 of the TV's own addresses, because Tizen does not let an app reach another
package's process on 127.0.0.1 but does let it reach the TV's LAN address. Requests from any other machine are refused.

It runs two kinds of commands as root, through Vetro: `app_launcher -s <appId>` to open the app you choose (closing
it first with `app_launcher -k` when Vetro's launcher says so), and `app_launcher -s org.tizen.tv-viewer` to show the
picture after you choose an input. When you uninstall an app from All apps, it asks Vetro to remove that package
(`/components/action`), with the same rule as Vetro's own page: a user package the TV marks removable, never Vetro
itself or this Home's app.

For the Audio tile it runs a small .NET helper (`helper/`, 9 KB) with the TV's own `dotnet`, as root: it reads and sets
Samsung's speaker selection (`sound_manager_get/set_speaker_selection`) and lists or connects the paired Bluetooth
devices (`bt_adapter_foreach_bonded_device`, `bt_audio_connect`), the calls Vetro's own launcher makes for its Audio
output card. The helper travels inside the Shard as base64 and is written to `share/lumen/bin` the first time,
checked against its SHA-256.

With Vetro TV Tuner on, a channel's HbbTV consent banner cannot be answered: the tuner's window is over it and holds
the remote, so OK and the arrows open the tuner's lists. Lumen looks at the broadcaster's page about once a second
while the tuner is on screen (through the DevTools port of Samsung's HbbTV app, on the TV itself): when the page has
asked for the arrows and OK and is asking about consent, the tuner is told to hide, and to come back once the banner
is answered. The words for consent are known in the languages of the countries that broadcast HbbTV; a banner in other
words is left as it was. A full HbbTV app (the red button) is not covered. It can be turned off on the settings page
(Live TV), and does nothing on a TV without the tuner.

It contacts Vetro on 127.0.0.1, Samsung's HbbTV app on the TV's own port 7014 (for the consent banners above),
Open-Meteo (if the weather comes from the internet), your Home Assistant (if you connect it) and raw.githubusercontent.com (only to download a wallpaper set you choose, checked against its
SHA-256). With radio enabled the TV also contacts your chosen logo hosts when displaying logos
and your stream provider when playing a station. The Home Assistant token stays in the Shard's settings on the TV.

## Internet radio and idle view

Contributed by [thonglorais](https://github.com/thonglorais) ([#1](https://github.com/itsjustdeepred/lumen/pull/1)).

![The radio row, a station playing](docs/screenshots/radio.png)

![At rest with a station playing](docs/screenshots/radio-rest.png)

In **Vetro Shards → Home → Internet radio**, turn on **Show radio row** and fill in up to six
station names and direct public audio stream URLs. All slots start empty. Use HTTPS where possible
and leave credentials out of URLs. Codec support depends on the TV. Upload a logo (PNG, JPEG or WebP
up to 5 MB) or provide a logo URL. A local upload takes priority until removed.

Press OK on a station to play or stop it. The buffer target is 10 seconds by default (0–60).
When the TV stops reporting progress, playback can start early. **Require the full buffer** instead
cancels the attempt after the target time plus 10 seconds. LIVE and the animated bars follow playback
progress. Hiding Lumen stops playback. Entering the idle view keeps the radio playing.

The idle timeout includes 30 seconds. With the radio row enabled, the idle view keeps the current
station, clock, weather and configured sensor readings together. **Customize the idle info row**
works independently of the radio. Choose Top or Bottom and set the text from black (0%) to white
(100%). This leaves the wallpaper and uploaded logos unchanged.

### Optional startup (experimental)

Enable **Open Lumen on power on or wake** to request a launch after boot or a detected wake.
Enable radio playback separately. Select a fixed slot or play a station once to remember it, even
after a manual stop. The optional 0–30 second delay precedes buffering. In the local preview,
**Simulate power on** tests station selection and playback without launching a TV app.

Boot time, Vetro reconnects and timer gaps are hints. A reconnect can trigger a false wake.
Lumen checks the display and foreground app before requesting a launch. An unknown foreground app,
another app or a screen saver can prevent startup. An HDMI input shown by the TV viewer may be
covered. Firmware and autoplay restrictions vary. Both switches default to off.

## Build and preview

```
scripts/build.sh                  # dist/lumen-<version>.vplugin and dist/Lumen.wgt (unsigned)
scripts/deploy.sh <tv-ip>         # install or update the Shard through Vetro's API (pairing off)
python3 dev/make-demo.py          # once: the made-up apps, icons and wallpapers of the preview
node dev/run.js                   # the preview: Home on http://127.0.0.1:18131/, settings on
                                  # http://127.0.0.1:18100/plugins/lumen/api/ui
node dev/keys.mjs out.png Down Right   # drive the Home with remote keys and take a screenshot
```

`scripts/build.sh` builds the audio helper when .NET SDK 8.0.100 (the one in `helper/global.json`; `DOTNET=` can point at
it) is there, so the DLL is byte for byte the one the catalog rebuilds (otherwise it keeps the committed
`audio-helper.json`) and uses Vetro's own packer (it clones the Vetro repository into `~/.cache/vetro-src` the first time).
The Shard is plain ES5 for the Node versions Vetro runs on (4.4 to 20).

## Credits

- [Glasshouse](https://github.com/rorygallagher2024/glasshouse) by Rory Gallagher, the model for the Glass look.
- [glasshouse-wallpapers](https://github.com/rorygallagher2024/glasshouse-wallpapers), pictures by
  [@Nutcasey](https://github.com/Nutcasey), downloaded to the TV when chosen and not included here.
- [Hearth](https://github.com/rudra-avatar/Hearth) by rudra-avatar (MIT), the model for the Minimal look; the Hearth
  wallpaper set is four of its bundled photos (marked public domain by its maintainer), in
  [`wallpapers/hearth`](wallpapers/hearth): the TV downloads them from there when the set is chosen and checks their SHA-256.
- [Open-Meteo](https://open-meteo.com/) for the weather (CC BY 4.0); the Home credits it in a corner.
- [Outfit](https://github.com/Outfitio/Outfit-Fonts) and [Manrope](https://github.com/davelab6/manrope), SIL Open
  Font License 1.1 (`assets/fonts`).
- [Vetro](https://github.com/andrearicci93/vetro), which makes all of this possible.

Lumen was written with the help of an AI coding assistant (Claude). The author reviewed the code and tested it
on their own Samsung TV (Tizen 9.0, Vetro 0.7.3).

## License

MIT, see [LICENSE](LICENSE).
