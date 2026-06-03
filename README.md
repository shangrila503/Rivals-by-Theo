# Rivals V1

**Rivals** is a kid-friendly, Roblox-style third-person arena shooter prototype built for **Godot 4** with only built-in primitives, simple materials, and GDScript.

The V1 goal is a first playable prototype: colourful, safe, simple, and expandable.

## How to Open

1. Install Godot 4.2 or newer.
2. Open Godot Project Manager.
3. Choose **Import**.
4. Select this repository folder: `Rivals-by-Theo`.
5. Open `project.godot`.
6. Press **Play**.

## How to Test

From the main menu:

- **New Game** starts a free-for-all bot match.
- **Continue Game** loads the last saved map/progress where possible.
- **Shooting Practice** opens the target practice arena.
- **Options** adjusts mouse sensitivity, music volume, and SFX volume.
- **Customisation** shows exciting coming-soon placeholders.

## Controls

- **W, A, S, D**: Move
- **Mouse**: Look / aim
- **Left Mouse**: Shoot
- **Right Mouse**: Aim zoom
- **Space**: Jump
- **Shift**: Sprint
- **R**: Reload
- **1, 2, 3**: Switch Pistol, Rifle, Shotgun
- **ESC**: Pause in match, return to menu in practice

## Included V1 Features

- Main menu with animated colourful block background.
- Options menu with saved settings.
- Single-player free-for-all arena match.
- 1 player versus 4 easy kid-friendly bots.
- First combatant to 10 eliminations wins.
- Victory / Defeat result screen with Play Again and Main Menu buttons.
- Pause menu with Continue, Retry Match, and Back to Main Menu.
- Blocky characters made from cube primitives.
- Third-person camera with aim zoom.
- Three basic weapons:
  - Pistol: accurate medium damage.
  - Rifle: fast lower-damage shots.
  - Shotgun: close-range multi-pellet blast.
- Cartoon muzzle flashes, hit pops, and elimination pops. No blood or gore.
- Health system, respawning, player HUD, bot health bars, and scoreboard.
- Three random maps:
  - Neon Blocks
  - Purple Yard
  - Yellow Arena
- Shooting practice arena with stationary targets and infinite ammo feel.
- Character colour palette for future selection.
- Placeholder code and UI for Water Gun, Fire Gun, and Electric Gun.
- Placeholder customisation menu for weapon wraps, gun charms, skin cases, and special gun cases.
- Simple save system for options, last selected weapon, last map, and scores.

## Suggested Version 2 Additions

- Character selection screen using the existing colour palette.
- Better bot navigation with NavigationRegion3D/NavMesh.
- More maps and rotating game modes.
- Fully implemented Water, Fire, and Electric guns.
- Unlockable wraps, charms, and skin cases.
- Music and sound effects generated or imported as free assets.
- Gamepad support.
- More polished animations and juice effects.
- Local split-screen or carefully designed online multiplayer later.

## Project Structure

```text
project.godot
scenes/
  characters/Player.tscn, Bot.tscn
  practice/PracticeMode.tscn
  ui/MainMenu.tscn, HUD.tscn, PauseMenu.tscn, ResultScreen.tscn
  world/GameWorld.tscn and maps/NeonBlocks.tscn, PurpleYard.tscn, YellowArena.tscn
scripts/
  autoload/SaveSystem.gd
  characters/Combatant.gd, Player.gd, Bot.gd, CharacterColors.gd
  practice/PracticeMode.gd
  ui/MainMenu.gd, HUD.gd, PauseMenu.gd, ResultScreen.gd
  weapons/WeaponData.gd and special weapon placeholders
  world/GameWorld.gd, MapBuilder.gd, MapScene.gd
```
