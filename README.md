# WSJ TC

Wolf Skevos-Jones's classic *Wolfenstein 3D* total conversions bundled together in UZDoom on AFADoomer's [Wolf3D TC 3.0](https://github.com/AFADoomer/Wolf3D-TC-3.0):

- **Coming of the Storm** (2004, 19 levels, `COT`)
- **Project: Eisenritter** (2002, 20 levels, `EIS`)
- **Castle Totenkopf SDL** (2010, 21 levels, `CTK`)
- **Castle Totenkopf v1.2** (2000, 21 levels, `CTO`)
- **Operation: Heimzahlung** (2001, 22 levels, `HZL`)

**Quick links:** [The Games](#the-games) · [How it fits together](#how-it-fits-together) · [Setup on Windows](#setup-on-windows) · [Setup on Linux](#setup-on-linux) · [Screenshots](#screenshots) · [Options & Controls](#options-controls--cheats)

<table>
<tr>
<td width="33%"><img src="docs/images/cot-title.png" alt="Coming of the Storm title screen"></td>
<td width="33%"><img src="docs/images/eis-title.png" alt="Project: Eisenritter title screen"></td>
<td width="33%"><img src="docs/images/ctk-title.png" alt="Castle Totenkopf SDL title screen"></td>
</tr>
<tr>
<td align="center"><sub>Coming of the Storm (2004)</sub></td>
<td align="center"><sub>Project: Eisenritter (2002)</sub></td>
<td align="center"><sub>Castle Totenkopf SDL (2010)</sub></td>
</tr>
<tr>
<td><img src="docs/images/tc-cot1.png" alt="Coming of the Storm — Approaching the Castle"></td>
<td><img src="docs/images/tc-eis1.png" alt="Project: Eisenritter — Floor 1"></td>
<td><img src="docs/images/tc-ctk1.png" alt="Castle Totenkopf SDL — Breakout"></td>
</tr>
<tr>
<td align="center"><sub>Coming of the Storm — <i>Approaching the Castle</i></sub></td>
<td align="center"><sub>Project: Eisenritter — <i>Floor 1</i></sub></td>
<td align="center"><sub>Castle Totenkopf SDL — <i>Breakout</i></sub></td>
</tr>
</table>

---

## The Games

Built as a single multi-game `GameExtension` bundle:

- **Coming of the Storm (`COT`)** — 19 levels spanning castle approaches, SS offices, underground cells, cursed caves, *Limbo*, and supernatural cathedrals, with each level's own IMF AdLib track (matched to the songs of the LZWolf port), the Spear of Destiny palette it uses, custom colored dynamic lights (red lamps, torches, acid pools, Tesla coils, portal orbs), and authentic `VGAGRAPH` screens. Its own enemies (SS Officers, Elite SS, Wehrmacht, mutants, priests, the Archpriest, the armed TotenMutant and its phases), weapons (rifle, StG, rocket launcher, flamethrower) and pickups, as `CSTORM.EXE` and the LZWolf port have them, and its own statics (`CotActors.zs`).
- **Project: Eisenritter (`EIS`)** — 20 levels (including 2 secret floors) infiltrating an alpine Nazi facility to stop the *Eisenritter* ("Iron Knight") project. Read from `WOLF3D.EXE`'s Borland debug symbols: each level's own song (`_songs[]`) and ceiling colour, the snow floors, EIS's enemies and bosses (Snow SS, scientists, cyborgs, turrets, the Iron Knight), its flamethrower, Panzerfaust and Blitzgewehr with fuel, missiles and cells, the lab force fields, laser emitters, electric arcs and acid streams, drinkable puddles, and its digitized and AdLib sounds.
- **Castle Totenkopf SDL (`CTK`)** — 21 seamless levels (18 campaign + 3 secret floors: *Splintered Cells*, *Stasis*, *Death's Head*), ported from its released source: per-tile textured floors and ceilings, walls from the right pages, each map's own OGG track and settings from its corners (floor/ceiling colours, the parallax night sky on *Barracks*, *Renovation* and *Escape*, the green poison gas of the *Gas Chamber*), ambience by floor area (halls, prisons, machines, dripping, battle), enemy-blocking and key-locked tiles, acid pools, alert and exit tiles, mounted MG42s you man, the flak gun assembled from three parts, armor, power armor and the healing orb, its 15 weapons, enemies, bosses, doors (one-way and Totenkopf seals) and status bar.
- **Shared modern enhancements** — Per-game save/load isolation (`COTS` / `EIS` / `CTK`), **Use Dynamic Lights** (on by default), **Distance Shading** slider (`0.0`–`2.0`), **Field of View** slider (`75`–`120`), and full Wolf3D TC HUD/compatibility options.

---

## How it fits together

Three pieces make up a working install. This repo is only the second one:

| Piece | Where it comes from | Built into |
|---|---|---|
| **The Wolf3D TC** (the base game) | AFADoomer's repo (with `GameExtension` hooks), cloned next to this one | `run/Wolf3D-TC.ipk3`, loaded as the IWAD |
| **The WSJ TC mod** (this repo) | this repo | `run/WsjTc.pk3`, loaded on top of the TC |
| **The game data** | your own free copies of `cstorm.zip`, `prjeisen.zip`, and `totenkopf.zip` | `*.COT`, `*.EIS`, `*.CTK` in `run/`, plus `run/WsjTc-data.pk3` |

No copyrighted game data is stored in this repository.

```
some-folder/
├── Wolf3D-TC-3.0/            ← the TC (branch areyep-dev)
└── wsj-tc/                   ← this repo
    ├── run/                  ← the game folder (not in git; created during setup)
    │   ├── VSWAP.COT  GAMEMAPS.COT  MAPHEAD.COT  …
    │   ├── VSWAP.EIS  GAMEMAPS.EIS  MAPHEAD.EIS  …
    │   ├── VSWAP.CTK  GAMEMAPS.CTK  MAPHEAD.CTK  …
    │   ├── WsjTc-data.pk3    ← VGAGRAPH pictures & articles for all 3 games
    │   ├── Wolf3D-TC.ipk3    ← built from ../Wolf3D-TC-3.0
    │   └── WsjTc.pk3         ← built from this repo
    ├── Scripts/ Data/ tools/ …
    └── tools/ docs/
```

---

## Setup on Windows

### What you need

| Tool | Used for | Where to get it |
|---|---|---|
| [UZDoom](https://github.com/UZDoom/UZDoom) 5.x | the engine (requires ZScript 5.0) | release zip; put `uzdoom.exe` on `PATH` or set `$env:UZDOOM` |
| Git | cloning the TC and this repo | [Git for Windows](https://git-scm.com/download/win) |
| Python 3 (3.11+) | staging and building | [python.org](https://www.python.org/downloads/); run as `py` |
| Pillow | exporting VGAGRAPH pictures | `py -m pip install pillow` |

### Steps

```powershell
git clone -b areyep-dev https://github.com/ksavery/Wolf3D-TC-3.0.git
git clone https://github.com/ksavery/wsj-tc.git
cd wsj-tc
```

Stage your copies of `cstorm.zip`, `prjeisen.zip`, and `totenkopf.zip` into `run\` via `py tools\stage.py --source $HOME\Downloads`, then build and launch:

```powershell
py tools\build.py
uzdoom -iwad run\Wolf3D-TC.ipk3 -file run\WsjTc.pk3 run\WsjTc-data.pk3 run\VSWAP.COT run\GAMEMAPS.COT run\MAPHEAD.COT run\VSWAP.EIS run\GAMEMAPS.EIS run\MAPHEAD.EIS run\VSWAP.CTK run\GAMEMAPS.CTK run\MAPHEAD.CTK
```

---

## Setup on Linux

### What you need

| Tool | Used for | Where to get it |
|---|---|---|
| [UZDoom](https://github.com/UZDoom/UZDoom) 5.x | the engine | distro package, AUR `uzdoom-bin`, or `UZDOOM=/path/to/uzdoom` |
| `git`, `bash`, `python3` | cloning, scripts and building | your distro |
| Pillow | exporting VGAGRAPH pictures | `python-pillow` or `pip install pillow` |

### Steps

```bash
git clone -b areyep-dev https://github.com/ksavery/Wolf3D-TC-3.0.git
git clone https://github.com/ksavery/wsj-tc.git
cd wsj-tc

# Stage all 3 WSJ games + export all 306 VGAGRAPH PNGs & articles
python3 -I tools/stage.py --source ~/Downloads

# Build and play
python3 -I tools/build.py
tools/play.sh
```

Headless smoke test (jump to any game and floor with `+wsj_tc_startmap EXT:slot`):

```bash
tools/headless.sh 15 +wsj_tc_startmap COT:0 +map Level +wolfmod_test smoke
tools/headless.sh 15 +wsj_tc_startmap EIS:0 +map Level +wolfmod_test smoke
tools/headless.sh 15 +wsj_tc_startmap CTK:0 +map Level +wolfmod_test smoke
```

---

## Screenshots

### Dynamic Lights & Distance Shading, before and after

Toggle live from **Options → Wolf3D TC Options**:

<table>
<tr><th></th><th width="45%">Dynamic Lights On (default)</th><th width="45%">Dynamic Lights Off (classic)</th></tr>
<tr>
<td><b>Coming of the Storm — Interrogation</b></td>
<td><img src="docs/images/set-lights-cot-on.png" alt="Coming of the Storm — Interrogation, dynamic lights on"></td>
<td><img src="docs/images/set-lights-cot-off.png" alt="Coming of the Storm — Interrogation, dynamic lights off"></td>
</tr>
<tr>
<td><b>Castle Totenkopf — Interrogation</b></td>
<td><img src="docs/images/set-lights-ctk-on.png" alt="Castle Totenkopf — Interrogation, dynamic lights on"></td>
<td><img src="docs/images/set-lights-ctk-off.png" alt="Castle Totenkopf — Interrogation, dynamic lights off"></td>
</tr>
<tr>
<td><b>Eisenritter — Floor 13</b></td>
<td><img src="docs/images/set-lights-eis-on.png" alt="Eisenritter — Floor 13, dynamic lights on"></td>
<td><img src="docs/images/set-lights-eis-off.png" alt="Eisenritter — Floor 13, dynamic lights off"></td>
</tr>
</table>

<sub>With dynamic lights on, the lamps light the floor and walls around them and the rest of the room is shaded a little darker; off is the classic look, with the light pools painted into the lamp art.</sub>

---

## Options, Controls & Cheats

- **Game Picker**: Select **Coming of the Storm**, **Project: Eisenritter**, or **Castle Totenkopf SDL** directly from the main Game Menu.
- **TC Options** (*Options → Wolf3D TC Options*):
  - **Use Dynamic Lights** (`g_dynamiclights`) — dynamic point lights on lamps/braziers/chandeliers + sector dimming.
  - **Distance Shading** (`wsj_tc_shadestrength`, `0.0` brightest – `2.0` darkest).
  - **Field of View** (`fov`, `75`–`120`).
  - Full HUD, border, fizzle-fade, and compatibility options.
- **Useful keys**:
  - `F1` — in-game *Read This!* manual
  - `Use` (`E` / `Space`) — open doors and secret pushwalls
  - Classic Wolf3D cheats (when *Wolf3D-style cheats* is enabled in TC Options)

---

## What's in this repo

- **Mod source** (packed into `WsjTc.pk3`): `ZScript.zs`, `Scripts/WsjTc/` (`Games.zs`, `Extension.zs`, `Lights.zs`), `Scripts/WolfModBase/`, `Data/TileCodes/{COT,EIS,CTK}.txt`, `Data/GraphicMaps/{COT,EIS,CTK}.txt`, `AnimDefs.{COT,EIS,CTK}.txt`, `MapInfo.txt`, `MenuDef.txt`, `CVarInfo.txt`.
- **`tools/`**: building (`build.py`), launching (`play.sh`), and offscreen verification (`headless.sh`).
- **`docs/images/`**: title and in-game UZDoom screenshots across all 3 games.

---

## License

The mod and its tools (everything in this repo) are licensed under the [GNU General Public License v3.0](LICENSE).

That covers this repo only. The Wolf3D TC it plugs into is AFADoomer's under the MIT license, and the original *Coming of the Storm*, *Project: Eisenritter*, and *Castle Totenkopf SDL* game data belong to Wolf Skevos-Jones (not included in this repo; you supply your own copies).

## Credits

- **Coming of the Storm**, **Project: Eisenritter**, **Castle Totenkopf SDL** — Wolf Skevos-Jones (WSJ).
- **Wolf3D TC 3.0** — AFADoomer; see `Credits.txt` in the TC.
- **UZDoom** — the UZDoom team ([github.com/UZDoom/UZDoom](https://github.com/UZDoom/UZDoom)).
- **Wolfenstein 3D** — id Software.
