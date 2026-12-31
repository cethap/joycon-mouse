# Joy-Con Mouse

**Turn a Nintendo Joy-Con into the mouse of your Mac.** Point with your wrist, click with the
trigger, scroll with the stick. Written entirely in [Blood](https://blood-lang.org).

[![Watch the film, 34 seconds](docs/film.jpg)](https://github.com/cethap/joycon-mouse/releases/download/v0.1.0/joycon-mouse-film.mp4)

| ![The guide of the first minutes](docs/guide.png) | ![Practice and settings](docs/home.png) |
| --- | --- |
| A guide watches the controller and goes on by itself | Measure your aim, tune speed and acceleration live |

*[En español, más abajo.](#en-español)*

## Does it work with mine?

| | |
| --- | --- |
| Joy-Con of the first Switch, right | Yes. Everything here was measured with one |
| Joy-Con of the first Switch, left | It should: same code, mirrored. It connects, but nobody has worked with it yet |
| **Joy-Con 2 (Switch 2)** | **No.** It speaks another protocol over Bluetooth LE. See [JoyMouse](https://github.com/myles-dean/joymouse), which uses its optical sensor |
| Mac with Apple silicon, macOS 15 or later | Yes. Tried on macOS 27.0 |
| Intel Mac | No |
| Linux, Windows | Not yet. The engine compiles and passes its tests on Linux arm64 (x86_64 not tried); reading the controller and moving the pointer are still to be written |

**Honestly:** in my hands it is accurate but slower than a trackpad (about 2 bits per second
against 4.5), and holding it up tires the wrist after a while. It shines away from the desk: on the
couch, standing, presenting.

## Install

1. Download `Joy-Con-Mouse.zip` from the [last release](https://github.com/cethap/joycon-mouse/releases/latest),
   unzip it and move **Joy-Con Mouse** to Applications.
2. Open it. It is not signed with a paid Apple certificate, so macOS stops it the first time:
   *System Settings > Privacy & Security > Open Anyway*.
3. The guide does the rest: permission, connecting, calibrating, first click.

Or build it yourself, with [Blood](https://github.com/anomalyco/blood) 0.0.28:

```sh
curl -fsSL https://blood-lang.org/install.sh | sh
./build.sh                          # tests, then builds everything into bin/
open "bin/Joy-Con Mouse.app"        # or bin/jcmouse in a terminal
```

## The permission

The mouse works while its window is open.

1. Allow it to control the computer; its window says how. In *Privacy & Security*:
   - macOS 27.3 or later: *System & App Protection Override > + > Joy-Con Mouse > Override System
     Protections*. macOS asks nothing and lists nobody by itself, and the page called
     *Accessibility* stays empty: it is for screen readers.
   - macOS 27.0 to 27.2: *Device Control and Data Access*. macOS 26 or before: *Accessibility*.

   This is a wide permission. The program only reads the Joy-Con and moves the pointer.
2. Pair the Joy-Con with that Mac. A Joy-Con remembers only the last computer it was paired with.

After a new build macOS asks for the permission again: remove the old entry with the minus button.

## Using it

Pair the Joy-Con once in Bluetooth settings (hold the small button on its rail). After that, any
button wakes it. Started from a terminal, the permission belongs to that terminal application.

## Buttons

The left Joy-Con is the mirror of the right one. Both can be used at once: the last one whose
click, lift or precision button you press moves the pointer.

| Right | Left | Does |
| --- | --- | --- |
| ZR | ZL | Click; hold to drag; twice for a double click |
| R | L | Right click |
| Stick | Stick | Scroll; press for the middle button |
| B | Down | Hold to lift the mouse and straighten the wrist |
| Y | Right | Hold for slow and precise |
| A | Left | Return |
| X | Up | Mission Control |
| SL / SR | SR / SL | Back / forward |
| + | − | Pause and go on |
| + and stick | − and stick | Pointer speed, remembered |

The trackpad always wins: touch it and the Joy-Con steps aside for a third of a second.
Leave the Joy-Con still on a table for 3 seconds the first time, and whenever the pointer drifts:
that is the only moment it calibrates. There the pointer also parks, and it wakes when picked up.
Pause it (+) before playing something that reads the Joy-Con in a browser.

## Settings

`~/.config/jcmouse/config.json` (or the folder in `JCMOUSE_HOME`). Every field is optional and a
wrong file is ignored. Changes are felt at once, from the practice window, with
`jcmouse set NAME VALUE`, or by editing the file.

| Field | Usual | Range |
| --- | --- | --- |
| `speed` | 1 | 0.3 to 3 |
| `acceleration` | 3 | 0 to 6 |
| `precision` | 0.35 | 0.05 to 1 |
| `scroll` | 2600 | 200 to 12000 pixels per second |
| `scroll_inverted` | false | |
| `double_click` | 0.5 | 0.1 to 2 seconds |

## How it is made

| File | What it holds |
| --- | --- |
| `joycon.blood` | The bytes of the controller and its factory calibration |
| `link.blood` | Waking the controller up, and again when it goes quiet |
| `aim.blood` | From turning to pixels: gravity, sensor error, filter, gain, lost reports |
| `engine.blood` | Clicks, drags, scrolling, pausing, letting go |
| `mac.blood`, `pointer.blood` | The only files that talk to macOS |
| `run.blood` | The loop, and the keeper that revives it |
| `replay.blood`, `record.blood` | Recordings of real hands |

What was learned from real hands, in recordings of one person:

- Pulling the trigger turns the hand 0.6 to 1.2 degrees, starting up to 90 ms before the button
  closes. The click goes back to the last calm moment before the pull.
- Bluetooth loses 1.5 to 3 % of the readings and some reports are late by up to 100 ms. Losses are
  filled in; time comes from the controller's clock.
- The sensor sometimes sends empty readings inside a good report.
- Calibrating while the hand moves takes slow approaches for sensor error, and the pointer sinks.
  It is only done on a table; the error stays the same for days.
- Letting go of the trigger turns the hand back 0.36 degrees to the same side for 100 ms. It is
  ignored, unless the hand is already leaving.
- A quick second click is often the correction of a miss: it must land where it points.
- A flatter curve looked better in simulation and was worse for the owner: more misses on small
  circles. It is slow for small movements (15 pixels per degree) and wide for sweeps.
- Filtering a tremor that is not there costs precision: it delays the hand and makes the pointer run on.
- Nothing is predicted: the pointer never goes on by itself.

## Checks

| Command | What it proves |
| --- | --- |
| `blood test` | Logic, random chaos, and a pretend person clicking buttons of 12 to 40 px |
| `tools/check-macos.sh` | Clicks, drags and scrolling reach a real window. Moves the pointer for 6 s |
| `tools/check-process.sh` | One copy only, revived if killed, clean on signals |
| `bin/jcmouse measure 60` | Speed with your controller, without moving the pointer |
| `bin/jcmouse replay FILE` | What the mouse would do with a recording |

## En español

**Convierte un Joy-Con en el mouse de tu Mac.** Apuntas con la muñeca, haces clic con el gatillo y
te desplazas con el stick. Hecho por completo en [Blood](https://blood-lang.org).

1. Descarga `Joy-Con-Mouse.zip` de la [última versión](https://github.com/cethap/joycon-mouse/releases/latest),
   descomprímelo y mueve **Joy-Con Mouse** a Aplicaciones.
2. Ábrelo. No está firmado con un certificado de pago de Apple, así que macOS lo detiene la primera
   vez: *Ajustes del Sistema > Privacidad y seguridad > Abrir igualmente*.
3. La guía hace el resto, en español: permiso, conexión, calibración y primer clic.

Funciona con el Joy-Con de la **primera Switch**, en Mac con chip Apple y macOS 15 o posterior. El
**Joy-Con 2 no funciona**: usa otro protocolo. En mis manos es preciso, pero más lento que un trackpad,
y sostenerlo cansa la muñeca con el tiempo. Donde brilla es lejos del escritorio.

## Not affiliated

An unofficial project, not affiliated with or endorsed by Nintendo. Joy-Con and Nintendo Switch are
trademarks of Nintendo. [MIT license](LICENSE).
