# Doom Fighters Enhanced

A third-person beat 'em up for Doom II. Chain punches, sweep a crowd with a kick, or hook an Arch-vile off its ledge and throw it into another demon.

**[Download the playable PK3](https://github.com/tuin-boop/DoomfightersEnhanced/releases/latest/download/DoomFighters-Enhanced.pk3)** · [All releases](https://github.com/tuin-boop/DoomfightersEnhanced/releases)

![Doom Fighters Enhanced](source/TITLEPIC.png)

## New in v0.3.2

Chain Hook now reaches **384 map units**, up 50% from 256. Pull an Arch-vile off a distant ledge with **H**. Both assisted and manual aiming use the longer range. The cooldown stays at five seconds.

## New in v0.3.1

- Practice all 15 drills in **Tutorial → Enter training ring**. Each drill supplies the charges you need. Press **Use** (E by default) to skip.
- The tutorial panel now sits in the upper right, glows cyan and turns green on success. Doomguy's portrait is centered in its frame.
- With melee auto-aim enabled, **Chain Hook** grabs the closest visible, pullable enemy in any direction, including Arch-viles on ledges. Disable melee auto-aim for manual targeting.
- The **Crucible** camera now follows the wider Hurricane Kick orbit across the whole combo, including the final slow-motion strike. Sword damage and timing are unchanged.

![Crucible camera during a four-enemy combo](showcase/Sword-Camera.png)

## New in v0.3.0

- Land 15 hits to roll **Fireball Barrage, Chain Lightning or Frost Shatter** in place of gun specials. Press **V** to cast.
- Face elite Barons, Mancubi, Cyberdemons and Spider Masterminds. Stagger them to open a finisher window. Choose red, gold, black or no outline in Fighter Options.
- Aim your Blast Dash and charged jump. Land a Sky Slam to clear a crowd.
- Watch Doomguy and the squad fight an endless battle in the brighter Hell title arena.

![The Infernal Ring in UZDoom](showcase/Infernal-Ring.gif)

## Balance update in v0.2.1

Kamehameha now scales from 15% power on maps with up to 25 living enemies to full power at 5,000. The enemy count is taken when charging begins. The blast weakens with distance, and walls halve the remaining damage. See the [damage table](GUIDE.md#kamehameha).

## New in v0.2.0

- Press **Q** to dash into a group and stun enemies for two seconds. Blast Dash recharges in eight seconds.
- Hold **G** or **R** to chain up to three saved Throws or Flurries. Finisher auto-walk has its own setting and starts enabled.
- Earn the **Crucible** with ten finisher kills. Use it three times to unlock a steerable **Kamehameha**.
- Hold **Space** for a charged jump, spin through a crowd with **C**, or aim a barrel throw with the new trajectory guide.

![Blast Dash in action](showcase/Blast-dash.png)

## Play

1. Install UZDoom and supply your own Doom II IWAD (`DOOM2.WAD`). This single-player build was tested with UZDoom 5.0.3 and OpenGL.
2. Load `DoomFighters-Enhanced.pk3` alongside Doom II. Voxel Doom 2.4 and the original mod are already included.
3. Start a new game with hardware rendering and 3D models enabled. Open **Fighter Options** to adjust the camera, assists, squad and filters.

With the files in the same folder on Windows, run

```powershell
.\uzdoom.exe -iwad DOOM2.WAD -file DoomFighters-Enhanced.pk3
```

The original practice maps are available with `map TEST1` and `map TEST2` in the console. Multiplayer is untested.

## Controls

Choose **Tutorial** on the main menu for hands-on training. **Fighter Options → Tutorial** opens the control guide.

See the [controls and gameplay guide](GUIDE.md) for all moves. Remap actions under **Fighter Options → Controls**. Running `exec controls.cfg` in the console applies the [optional preset](controls.cfg) and replaces the listed bindings.

## Credits

- **Edy Pagaza (Zheg)** created the original Doom Fighters v04b, including the Doomguy and Crucible models. See the [original credits](source/CREDITS) for the animation, camera and movement contributors.
- **Tuin** developed the enhanced edition.
- **Cheello** created Voxel Doom 2.4. This edition includes the voxel assets. The archive retains the Voxel Doom readme and [license](licenses/VoxelDoom.txt).

## Build from source

The repository contains the modifications and packaging tools. To play, use the compiled release above. To rebuild on Windows, use Python 3.12 and these inputs.

1. Place the original `DoomFighters.v04b.pk3` in the repository root.
2. Set `ACC_DIR` to the compiler folder containing `acc.exe`, `zcommon.acs` and the accompanying includes.
3. Set `VOXEL_DOOM` to the full path of Cheello's `VoxelDoom_v2.4.pk3`.
4. Run `python build.py`. This replaces the output `DoomFighters-Enhanced.pk3`, compiles ACS, packages the overrides and checks the archive against the original assets.
