# HPR Radio for Omarchy

Four small buttons in the Omarchy top bar for [HPR](https://hpr.org) (classic country radio):

| Button | Channel |
|---|---|
| **HPR1** | Traditional Classic Country |
| **HPR2** | Today's Classic Country |
| **HPR3** | Heartland Christmas (seasonal) |
| **HPR4** | Bluegrass Gospel |

- **Left click** plays a channel. Click the same channel again to stop, click another one to switch.
- **Right click** on any button stops the radio.
- The playing channel is highlighted. Its tooltip shows the current song.
- Works on horizontal and vertical bars. No root access, no background service, nothing is installed outside the plugin folder.

Playback is done by [mpv](https://mpv.io) in the background, steered by a small bundled script (`scripts/hpr-radio`) that you can also run in a terminal.

## Requirements

| Package | Needed for | On Omarchy 4.6 |
|---|---|---|
| `mpv` | playback | already installed |
| `socat` | controlling mpv | already installed |
| `jq` | reading the song title | already installed |
| `mpv-mpris` | showing the song title in the media widget | **install it** (no longer part of the base system) |

Only `mpv-mpris` is optional: without it the radio still plays, but the `omarchy.media` widget cannot show song titles (the tooltip of the active button still can).

If `mpv`, `socat` or `jq` is missing, the buttons say so in their tooltip and a click shows a notification instead of failing silently.

Omarchy plugin manifests have no field for package dependencies, so they are documented here and checked at runtime instead.

## Install

```bash
omarchy pkg add mpv-mpris
omarchy plugin add https://github.com/thaf-cgn/omarchy-hpr-radio.git --enable
```

`--enable` puts the buttons into the `centerEnd` section of the bar. Move them with `omarchy plugin enable io.github.thaf-cgn.hpr-radio --section left` (or any other section) if you prefer another spot.

### Song titles in the bar (optional)

The built-in media widget shows the current title of any MPRIS player, including this radio. It is off by default:

```bash
omarchy plugin enable omarchy.media --section centerEnd
```

### Fewer channels (optional)

To show only some channels, add a `channels` list to the widget entry in `~/.config/omarchy/shell.json`:

```json
{ "id": "io.github.thaf-cgn.hpr-radio", "channels": ["hpr1", "hpr2"] }
```

## Use from a terminal

```bash
~/.config/omarchy/plugins/io.github.thaf-cgn.hpr-radio/scripts/hpr-radio hpr2     # play / switch / stop
~/.config/omarchy/plugins/io.github.thaf-cgn.hpr-radio/scripts/hpr-radio status   # channel and song
~/.config/omarchy/plugins/io.github.thaf-cgn.hpr-radio/scripts/hpr-radio stop
```

## Already have a hand-made HPR setup?

This plugin uses its own private socket (`$XDG_RUNTIME_DIR/hpr-radio/`) and its own log file, so it does not interfere with an existing `radio` script or HPR command buttons. But two radios can of course play at the same time, so switch over completely:

1. Remove the four `command` modules (ids `hpr1` to `hpr4`) from `~/.config/omarchy/shell.json`. Keep a backup first.
2. Stop the old radio: `radio stop`.
3. Optionally delete `~/.local/bin/radio` and the old button script (for example `~/.config/omarchy/bar/scripts/hpr-button`).
4. Install this plugin as described above.

## Remove

```bash
omarchy plugin remove io.github.thaf-cgn.hpr-radio
```

`mpv-mpris` stays installed; remove it with `omarchy pkg drop mpv-mpris` if you do not need it elsewhere.

## Troubleshooting

- **A button does nothing:** run `scripts/hpr-radio check` (path above). It lists missing packages. Errors from mpv go to `~/.local/state/hpr-radio.log`.
- **No song title in the bar:** install `mpv-mpris` and enable `omarchy.media` (see above). Restart a running channel afterwards.
- **A channel is silent:** HPR sometimes changes its stream addresses or switches seasonal channels off (HPR3 is a Christmas channel). The addresses are listed at the top of `scripts/hpr-radio`.

## Notice about HPR

The streams belong to HPR (hpr.org) and its partners. This plugin is an unofficial, independent project and is not affiliated with or endorsed by HPR. It does not record, download, rebroadcast or modify any audio. It only plays HPR's public internet streams in your local mpv, the same way a media player would. Please support the station.

## License

[MIT](LICENSE) (the plugin code only, not the HPR streams).

---

## Kurz auf Deutsch

**HPR Radio** setzt vier Buttons (HPR1 bis HPR4) in die Omarchy-Leiste, mit denen du die Classic-Country-Sender von [hpr.org](https://hpr.org) abspielst.

- **Linksklick:** Sender abspielen. Derselbe Sender noch einmal stoppt, ein anderer Sender wechselt.
- **Rechtsklick:** Radio ausschalten. Der laufende Sender ist hervorgehoben, der Tooltip zeigt den aktuellen Song.

Installation:

```bash
omarchy pkg add mpv-mpris
omarchy plugin add https://github.com/thaf-cgn/omarchy-hpr-radio.git --enable
omarchy plugin enable omarchy.media --section centerEnd   # optional: Songtitel in der Leiste
```

`mpv`, `socat` und `jq` sind bei Omarchy 4.6 schon vorhanden, nur `mpv-mpris` muss nachinstalliert werden. Fehlt etwas, zeigen die Buttons es im Tooltip an.

Wenn du bereits eine eigene HPR-Lösung hast (vier `command`-Module `hpr1` bis `hpr4` in der `shell.json`, ein `radio`-Skript in `~/.local/bin`): Das Plugin nutzt eigene Dateien und stört sie nicht, aber zwei Radios gleichzeitig wären doppelt zu hören. Entferne also die vier Einträge aus der `shell.json`, stoppe das alte Radio mit `radio stop` und lösche optional `~/.local/bin/radio`.

Entfernen: `omarchy plugin remove io.github.thaf-cgn.hpr-radio`.

Die Streams gehören HPR (hpr.org). Dieses Plugin ist inoffiziell und spielt nur die öffentlichen Streams ab.
