# Controls and gameplay

## First-time tutorial

Fighter Training pauses the first single-player map on each profile. The four pages show your current bindings. Use Enter or Right to advance, Left to go back, or Esc to skip. You can also click the buttons. Reopen it from Fighter Options > Tutorial.

## Single-player cheat

Open the console with `~` during play and type `dfill`. This restores normal maximum health, preserves overheal, fills all three finishers, readies the weapon special, Crucible and Kamehameha, and clears Hook, Kick, Blast Dash and charged jump cooldowns. An already selected weapon stays selected. Repeat whenever needed.

## Controls

| Move | Keyboard / mouse | Xbox-style pad |
| --- | --- | --- |
| Move / camera | WASD / mouse | Left / right stick |
| Punch / kick combo | Hold left / right click | RT / LT |
| Jump / use | Space / E | A / X |
| Blast Dash (8 sec) | Q | B |
| Chain Hook (5 sec) | H | Unbound |
| Hurricane Kick (60 sec) | C | Unbound |
| Throw monster / grab barrel | G | LB |
| Weapon special | V | D-pad Up |
| Crucible (10 finisher kills) | B | Unbound |
| Kamehameha (3 sword uses) | K | Unbound |
| Flurry / throw carried weapon | R | Y |

## Fighter Options

The game opens directly to the main menu. In Fighter Options, set **Squad at map start** to Off, 1, 2 or 3 before entering a map. The red, blue and gold Marines share a three-member limit with rescued Marines. The squad follows player one.

Marines use a jab, cross and hook on a lone target. They switch to the full four-hit kick combo when at least two enemies are within the forward sweep. Landed punches and kicks build their own charges. A special earned mid-kick waits until the sequence finishes while a target stays in reach. Six hits unlock an aimed throw into another enemy or a Flurry, with a 10% chance of a Crucible dash instead. Fifteen hits earn an automatic weapon special (55% chaingun, 25% rocket launcher, 18% plasma rifle, 2% BFG). Allies keep your camera and meters free. They recover one health per second after five quiet seconds and regroup by teleport if separated for about 1.7 seconds or more than 1,600 map units away.

The saved assist settings for your fighter are on by default.

- Melee auto-aim lets held attacks pick the nearest monster. Turn it off to aim attacks yourself.
- Melee auto-walk controls movement on held punches and kicks.
- Fighter Options > Gameplay > Finisher auto-walk is on by default for held G and R, independently of melee auto-walk. With melee auto-aim off, point at the enemy to approach.
- Auto-target specials controls the weapon and Crucible target selection. Turn it off to use a single aimed target. The dash is part of the sword attack.
- Cinematic cameras controls the weapon and Crucible camera angles.

## Combat

- Hold primary attack (left mouse or RT) while unarmed to approach the nearest visible monster within 768 units, repeat the normal punch combo and move to the next monster after a kill. Release to cancel movement or finish the current strike. This uses the same direct approach as the finishers. For manual timing, tap the next strike just before recovery. The input buffer defaults to five game ticks. Set it to zero under Gameplay Settings to disable it.
- Hold left-click for quick single-target punches (3, 3, 3, 4 base damage). Hold right-click for a slower four-hit kick combo (5, 5, 5, 6 base damage to each visible enemy within a 140-degree forward arc and 60 units of reach). Each connected strike charges the meters once, regardless of how many targets it hits. Keep holding to repeat or release to stop chaining. The regular kick combo costs no HP.
- Running and jumping change the available attacks.
- Every six successful melee hits earn you one finisher, up to three. The upper-right counter shows ×1, ×2 or ×3. A successful Throw or Flurry spends one charge and keeps progress toward the next. When grounded and unarmed, face a nearby enemy and use G / LB to throw a throwable monster or R / Y to unleash a rapid flurry on one enemy, including Cyberdemons. A miss keeps your charge. G can still pick up barrels. R throws a carried weapon.
- Only kills with a Throw or Flurry fill the red Sword bar. At 10 finisher kills, press B while grounded and unarmed to activate the Crucible. The fighter dashes to a visible enemy within 768 units and chains to targets within 512 units for up to eight strikes or four seconds. Red speed lines and alternating slashes follow each dash. The final strike adds a crossed slash and brief single-player slow motion. No initial target means you keep the charge. The sword spends only its own meter and cannot recharge itself. Squad attacks do not count toward your total. Remap Sword in Fighter Options > Controls.
- For ordinary Throw and Flurry, tap the finisher for a close, aimed attack. Hold G or R (LB or Y on the optional preset) for about 0.14 seconds to approach the closest visible valid enemy within 768 units. Release before reaching them to stop without spending charge. The approach uses direct movement, stops at obstructions and does not navigate around walls. Throw ignores enemies without a throw animation. Once committed, the move completes automatically. With Finisher auto-walk and Melee auto-aim enabled, keep holding the same button to approach the next eligible enemy and spend another saved finisher. Release to keep unused charges.
- For Throw, hold forward at release for a low throw or back for a lob. Neutral keeps the original arc.
- Fifteen melee hits fill the cyan meter. The game rolls one weapon and shows its name. Press V or D-pad Up while unarmed to spend it. You can queue it during Flurry. If no visible enemy is in range the charge and choice stay ready. Once the attack starts, clearing the room ends it early. Weapon attacks cannot refill either bar.
- Weapon specials use a reverse angle up close. Beyond 176 map units the camera frames both fighters from the side, or from a diagonal or trailing angle when walls block the view. It returns to the close angle below 148 units to avoid flickering at the boundary. If all angles are blocked it uses the usual chase view.
- The chaingun (55%) and plasma rifle (18%) fire bursts across visible targets. The chaingun deals 3 base damage every three ticks for up to seven seconds. Plasma bolts deal 9 base damage, track moving targets and pass through squadmates. Walls still block them.
- The rocket launcher (25%) and BFG (2%) fire once per target within the seven-second attack window. The launcher fires every 0.6 seconds when lined up. Splash can hit the same enemy more than once. The BFG fires a voxel core that expands into a shell and breaks into fragments, with smaller bursts on nearby victims.
- The pistol, chainsaw and both shotguns are disabled in the draw. Their assets remain available for future tuning.
- Tight movement increases acceleration and braking. Regeneration leaves jump and running checks active. Gameplay preferences are saved with the profile.

## Settings and abilities

### Retro filter

In Fighter Options, cycle Retro filter between Off (default), PSX, PS2 and CRT. Changes apply immediately to the hardware-rendered scene and leave the HUD and menus sharp. PSX uses integer pixel blocks and dithered 15-bit color. PS2 softens edges and adds warm highlights. CRT adds scanlines, an RGB mask and curved edges. These are visual presets with no gameplay or frame-rate cap changes.

### Squad health

The player and each living Marine gain 20 maximum HP per full 100 living hostile monsters. The count follows spawns, deaths, removals and revivals, with a full recount every ten seconds. Current health scales proportionally, rounded to the nearest HP with a minimum of 1 for living fighters. Medikits and stimpacks heal up to the scaled maximum, bonus health can reach twice that maximum, and optional player regeneration stops at half.

A successful player Throw, Flurry or Crucible finisher restores 10% of current maximum health once per activation. The heal stops at normal maximum health and preserves any existing overheal. Each Marine gets the same heal for his own finishers. Weapon specials grant the player damage immunity from draw through lowering the gun. They do not heal the shooter.

### Chain Hook

Press H while grounded and empty-handed to reel in a visible, throwable monster within 256 units, including an Arch-vile on a ledge. The fighter follows a successful pull with a quick double punch. The hook skips bosses and enemies already within punching distance on the same level. Aim directly when melee auto-aim is off.

The five-second cooldown starts when the chain fires. A cast with no target costs nothing. The chain can lift a monster from below or swing it around a blocker. If the target dies, breaks line of sight or cannot reach you, the hook releases and refunds the cooldown. Solid walls still block the pull. Cinematic cameras enable the brief side view where space allows. Remap H under Fighter Options → Controls. Arch-vile blasts still damage the player and squad but no longer launch them.

### Voxels

Fighter Options > Voxels toggles UZDoom's r_drawvoxels setting for the current session. Off uses classic monster and item sprites, with sprite versions of the chain and BFG effects. The fighter, squad and held weapon models remain 3D. Voxel Doom remains bundled.

### Blood effects

Fighter Options > Gameplay > Max blood limits active custom drops, pools, mist, trails and cosmetic gibs. Auto (default) allows 256 below 500 living enemies, 128 at 500–999 and 64 from 1,000 up. Select Off or a fixed 32, 64, 128, 256, 512 or 1024. A per-tick limit also reduces large bursts. Corpses, damaging projectiles and engine decals are separate.

### Barrel throws

Press G next to a barrel to pick it up without spending a finisher. Aim with the camera and press R to throw. Follow the dotted arc to the predicted impact point. Look down to shorten the throw or up to extend it. With melee auto-aim enabled, looking straight at a monster near level pitch sets the range. Low ceilings flatten the arc. Moving monsters may leave the predicted path.

### Kamehameha

Each successful Crucible activation adds one point to KAME, regardless of how many targets the sword hits. A missed activation adds nothing. At 3/3, press K once while grounded and empty-handed. Remap it under Fighter Options > Controls. The charge is spent on activation.

Doomguy braces in place and gathers energy for 8.24 seconds. Aim with the mouse or camera stick. Keep steering as the beam fires until 14.09 seconds. The explosion stays at the final impact point and fades out by 17.28 seconds. Incoming damage is reduced by 95% for the entire sequence, including the fade. Fractional damage carries over between hits.

Damage scales with the living enemy count when you activate the attack. It stays fixed as enemies die or spawn. Power changes smoothly between the following values.

| Living enemies | Power | Beam per hit | Blast at center |
| --- | --- | --- | --- |
| 0–25 | 15% | 39 | 525 |
| 50 | 20% | 52 | 700 |
| 100 | 30% | 78 | 1,050 |
| 250 | 40% | 104 | 1,400 |
| 500 | 50% | 130 | 1,750 |
| 1,000 | 65% | 169 | 2,275 |
| 2,500 | 80% | 208 | 2,800 |
| 5,000+ | 100% | 260 | 3,500 |

The beam reaches 2,048 units and hits every four ticks within 94 units of impact. It stops at walls. The blast deals 100% of its scaled damage at the center, 65% halfway out and 30% at the 1,248-unit edge. Walls between the blast and an enemy halve that damage again. Both attacks spare allies. Combat shaders controls the screen effects. Cinematic cameras controls the charge orbit and explosion pullback.

### Charged jump

When unarmed, tap Space (A on the pad) and release for a normal jump. Hold for about half a second to crouch and launch automatically with a white-blue shockwave. Release before pressing again for the next jump. Move during the windup and steer in the air with the movement keys or left stick. Low ceilings limit the height. The charged jump takes 15 seconds to recharge from launch. During that time, Space or A gives a normal jump. Combat shaders controls the screen effects for the charged jump, Hurricane Kick and sword.

### Crowd control

The bottom-right power bars track Chain Hook (H, cyan, 5 seconds), Hurricane Kick (C, orange, 60 seconds) and charged jump (Space, blue, 15 seconds). The fourth tracks Blast Dash (Q, gold, 8 seconds). The fifth counts finisher kills toward the sword. The sixth counts sword activations toward Kamehameha. Each timed bar fills smoothly, counts down in seconds and flashes when ready. Turn them off under Fighter Options > Gameplay > Power bars to get a reminder only when you press the button early.

Press C on the ground while unarmed for Hurricane Kick. It costs no health. The 60-second cooldown starts when the move begins. Each enemy you kill removes one second, including kills during the kick. Five rotations pull visible enemies inward from up to 224 units away and hit for 9 damage per pass within 160 units. The last strike deals 15 damage and knocks enemies away. In single-player the action slows around the fighter and briefly freezes at impact. Turn off Fighter Options > Gameplay > Combat shaders to remove the high-contrast impact frame and speed lines. The orbit follows the Cinematic cameras setting.

R activates Flurry. B activates the Crucible. Press Q on the ground for Blast Dash. Melee auto-aim favors visible enemies in front within 250 units of their hitboxes. With no target or auto-aim off, you dash straight ahead. The burst deals 14 damage at close range and 7 farther out, up to 108 units. Surviving enemies are stunned for two seconds. Gold sparks circle them until they recover. The blast spares allies and recharges in eight seconds.
