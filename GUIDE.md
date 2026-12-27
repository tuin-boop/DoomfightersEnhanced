# Controls and gameplay

| Move | Keyboard / mouse | Xbox-style pad |
| --- | --- | --- |
| Move / camera | WASD / mouse | Left / right stick |
| Punch / kick combo | Hold left / right click | RT / LT |
| Jump / use | Space / E | A / X |
| Dash | Q | B |
| Chain Hook (5 sec) | H | Unbound |
| Hurricane Kick (10 HP) | C | Unbound |
| Throw monster / grab barrel | G | LB |
| Weapon special | V | D-pad Up |
| Flurry / Crucible / throw carried weapon | R | Y |
| Toggle lock | F | Right stick click |
| Cycle targets | X | RB |

## Fighter Options

The game opens directly to the main menu. In Fighter Options, set **Squad at map start** to Off, 1, 2 or 3 before entering a map. The red, blue and gold Marines share a three-member limit with rescued Marines. The squad follows player one.

Marines use a jab, cross and hook on a lone target. They switch to the full four-hit kick combo when at least two enemies are within the forward sweep. Landed punches and kicks build his own charges. A special earned mid-kick waits until the sequence finishes while a target stays in reach. Six hits unlock an aimed throw into another enemy or a Flurry, with a 10% chance of a Crucible dash instead. Fifteen hits earn an automatic weapon special (55% chaingun, 25% rocket launcher, 18% plasma rifle, 2% BFG). Allies keep your camera and meters free. They recover one health per second after five quiet seconds and regroup by teleport if separated for about 1.7 seconds or more than 1,600 map units away.

The four saved assist settings for your fighter are on by default.

- Melee auto-aim lets held attacks pick the nearest monster. Turn it off to aim attacks yourself. A manual lock still selects a target.
- Auto-walk controls movement on held punches, kicks, Throw and Flurry. With targeting off the walk follows only a manual lock. With walking off you can punch or kick in place.
- Auto-target specials controls the weapon and Crucible target selection. Turn it off to use a single aimed or locked target. The dash is part of the sword attack.
- Cinematic cameras controls the weapon and Crucible camera angles.

## Combat

- Hold primary attack (left mouse or RT) while unarmed to approach the nearest visible monster within 768 units, repeat the normal punch combo and move to the next monster after a kill. Release to cancel movement or finish the current strike. This uses the same direct approach as the finishers. For manual timing, tap the next strike just before recovery. The input buffer defaults to five game ticks. Set it to zero under Gameplay Settings to disable it.
- Hold left-click for quick single-target punches (3, 3, 3, 4 base damage). Hold right-click for a slower four-hit kick combo (5, 5, 5, 6 base damage to each visible enemy within a 140-degree forward arc and 60 units of reach). Each connected strike charges the meters once, regardless of how many targets it hits. Keep holding to repeat or release to stop chaining. The regular kick combo costs no HP.
- Both attacks together trigger the original hurricane kick. Running and jumping change the available attacks.
- Six successful melee hits trigger a finisher announcement. A gold reminder stays until you spend the charge. Keep fighting to save the charge. When grounded and unarmed, face a nearby enemy and use G / LB to throw a throwable monster or R / Y to unleash a rapid flurry on one enemy, including Cyberdemons. A miss keeps your charge. G can still pick up barrels. R throws a carried weapon.
- Each completed finisher charge has a 10% chance to offer Crucible instead of Flurry. When CRUCIBLE READY appears, press R / Y while unarmed to dash to the nearest visible enemy within 768 units. The fighter slashes once per target and chains to enemies within 512 units for up to eight strikes or four seconds. The elevated camera follows the dash. No initial target keeps the charge. G / LB can still spend it on Throw. The Crucible is exclusive to this finisher. Chainsaw and Berserk spawn points no longer grant swords.
- For ordinary Throw and Flurry, tap the finisher for a close, aimed attack. Hold G or R (LB or Y on the optional preset) for about 0.14 seconds to approach the closest visible valid enemy within 768 units. Release before reaching them to stop without spending charge. The approach uses direct movement, stops at obstructions and does not navigate around walls. Throw ignores enemies without a throw animation. Once committed, the move completes automatically.
- For Throw, hold forward at release for a low throw or back for a lob. Neutral keeps the original arc.
- Fifteen melee hits fill the cyan meter. The game rolls one weapon and shows its name. Press V or D-pad Up while unarmed to spend it. You can queue it during Flurry. If no visible enemy is in range the charge and choice stay ready. Once the attack starts, clearing the room ends it early. Weapon attacks cannot refill either bar.
- Weapon specials use a reverse angle up close. Beyond 176 map units the camera frames both fighters from the side, or from a diagonal or trailing angle when walls block the view. It returns to the close angle below 148 units to avoid flickering at the boundary. If all angles are blocked it uses the usual chase view.
- The chaingun (55%) and plasma rifle (18%) fire bursts across visible targets. The chaingun deals 3 base damage every three ticks for up to seven seconds. Plasma bolts deal 9 base damage, track moving targets and pass through squadmates. Walls still block them.
- The rocket launcher (25%) and BFG (2%) fire once per target within the seven-second attack window. The launcher fires every 0.6 seconds when lined up. Splash can hit the same enemy more than once. The BFG fires a voxel core that expands into a shell and breaks into fragments, with smaller bursts on nearby victims.
- The pistol, chainsaw and both shotguns are disabled in the draw. Their assets remain available for future tuning.
- Lock-on favors visible enemies near the center of the view. Cycle moves clockwise. Losing sight for more than ten ticks or moving 384 map units away releases the lock.
- Tight movement increases acceleration and braking. Regeneration leaves jump and running checks active. Gameplay preferences are saved with the profile.

## Settings and abilities

### Retro filter

In Fighter Options, cycle Retro filter between Off (default), PSX, PS2 and CRT. Changes apply immediately to the hardware-rendered scene and leave the HUD and menus sharp. PSX uses integer pixel blocks and dithered 15-bit color. PS2 softens edges and adds warm highlights. CRT adds scanlines, an RGB mask and curved edges. These are visual presets with no gameplay or frame-rate cap changes.

### Squad health

The player and each living Marine gain 20 maximum HP per full 100 living hostile monsters. The count follows spawns, deaths, removals and revivals, with a full recount every ten seconds. Current health scales proportionally, rounded to the nearest HP with a minimum of 1 for living fighters. Medikits and stimpacks heal up to the scaled maximum, bonus health can reach twice that maximum, and optional player regeneration stops at half.

A successful player Throw, Flurry or Crucible finisher restores 10% of current maximum health once per activation. The heal stops at normal maximum health and preserves any existing overheal. Each Marine gets the same heal for his own finishers. Weapon specials grant the player damage immunity from draw through lowering the gun. They do not heal the shooter.

### Chain Hook

Press H while grounded and empty-handed to reel in a visible, throwable monster within 256 units, including an Arch-vile on a ledge. The fighter follows a successful pull with a quick double punch. The hook skips bosses and enemies already within punching distance on the same level. Use a manual lock to choose a target or aim directly when melee auto-aim is off.

The five-second cooldown starts when the chain fires. Press H during cooldown to see the remaining seconds. A cast with no target costs nothing. The chain can lift a monster from below or swing it around a blocker. If the target dies, breaks line of sight or cannot reach you, the hook releases and refunds the cooldown. Solid walls still block the pull. Cinematic cameras enable the brief side view where space allows. Remap H under Fighter Options → Controls. Arch-vile blasts still damage the player and squad but no longer launch them.

### Voxels

Fighter Options > Voxels toggles UZDoom's r_drawvoxels setting for the current session. Off uses classic monster and item sprites, with sprite versions of the chain and BFG effects. The fighter, squad and held weapon models remain 3D. Voxel Doom remains bundled.

### Blood effects

Fighter Options > Gameplay > Max blood limits active custom drops, pools, mist, trails and cosmetic gibs. Auto (default) allows 256 below 500 living enemies, 128 at 500–999 and 64 from 1,000 up. Select Off or a fixed 32, 64, 128, 256, 512 or 1024. A per-tick limit also reduces large bursts. Corpses, damaging projectiles and engine decals are separate.

### Crowd control

Press C on the ground while unarmed to spend 10 HP for a spinning kick. It hits visible enemies all around you for 15 damage within 160 units of their hitboxes. You need at least 11 HP. R remains Flurry / Crucible. Q favors your manual lock, then a nearby visible enemy if Melee auto-aim is enabled. With no valid target it dashes in your facing direction.
