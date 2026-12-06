# Planet Attack

A 2D strategy game made for the BCSS Game Jam 2026 and still being developed after it. The player places units in orbit around an enemy planet. The units then fight the planet's defenders, shields and the planet itself on their own. Each unit and projectile costs budget, and its cost goes up every time it is placed. See `README.md` for the player-facing description.

- Engine: Godot 4.6 (GDScript only). The Godot project lives in `godot-source/`.
- The repo root also has source art (`.aseprite` files, `paint sprites/`) outside the Godot project.

## Rules

1. **The user writes most of the code.** AI help is for boilerplate, refactors and general assistance. The user wants to stay closely involved and understand how the project works.
   - Keep changes focused on what was asked. Don't redesign systems or add features nobody requested.
   - Before a large or structural change, describe the plan and check with the user.
   - After making changes, explain what changed and why, in enough detail that the user can follow the code. Point out anything non-obvious.
   - When the user is writing a feature themselves, give advice and review rather than taking over.
2. **Use static typing everywhere.** `untyped_declaration` is set to error in `project.godot`.
   - Use `:=` where the type can be inferred. Otherwise give an explicit type (`var x: PlayerData = ...`), for example when the value comes from a ternary with mixed types, a `%Node` / `$Node` property, or anything that returns a Variant.
   - Every function declares a return type, including `-> void`.
   - Every parameter is typed, including those with defaults (`priority := false`, `payload: Payload = null`).
   - Prefix unused parameters with `_` (`_delta: float`).
   - Use the typed variants of built-in functions (`minf`, `maxf`, `signf`, `absf`, ...) so that `:=` can infer the result.
   - Exception: property setters can't take a type hint (`set(value):`), so leave them untyped.
   - `unsafe_*` warnings (property access, method access, cast, call argument) are advisory, not a rule. GDScript doesn't narrow the type after an `is` check, so prefer `var p := x as Planet` then `if p:` over `is` followed by untyped access. Use typed `@onready` references (`@onready var name_label: Label = %Name`) for nodes a script uses. Don't contort code just to silence a warning.
3. **Don't change `project.godot` warning settings** unless asked.

## Architecture overview

### Layout (`godot-source/`)
- `autoload/`: the `Game`, `Config` and `Sound` singletons.
- `units/_shared/`: unit base code and scenes; `behaviours/movement/` and `behaviours/targeting/`.
- `units/attacker/<unit>/`, `units/defender/<unit>/`: one folder per unit with its `_data.tres`, `_body.tscn` and `_frames.tres`, plus any projectile it fires. Projectiles used by several units go in that side's `_shared/`. Rosters and teams: `units/attacker/attacker_roster.tres`, `units/teams/`. Shared `Armor` resources (one per armour class, no team prefix, also used by the planet): `units/armor/`.
- `weapons/` (with `projectiles/`), `planet/` (with `presets/`), `levels/` (`_shared/` code, `campaign/`, `tutorials/`, `test/`, `_level_template.tres`), `ui/`.
- `audio/sfx/` holds the raw `.wav` files; `audio/streams/{weapons,impacts,deaths}/` holds the streams that game data references.
- `spritesheets/` holds the exported PNG sheets. Their Aseprite sources are in `art/` at the repo root, outside the Godot project (the editor hides `.aseprite` files, so they're easy to delete by accident).

### Naming
- Lowercase `snake_case` everywhere. A script's file name is the snake_case of its `class_name` (`ShipMovement` → `ship_movement.gd`). Group related scripts with folders, not name prefixes.
- Units: `<team>_<chassis>_<weapon>_<kind>`, e.g. `red_light_laser_body.tscn`, `blue_orbital_missile_frames.tres`. Team is `red` (attacker) or `blue` (defender). Chassis is `light`, `heavy`, `orbital` or `ground`; `dropship` and `rocket` are special cases. Kind is `_data`, `_body`, `_frames`, `_projectile` or `_projectile_frames`.
- A rocket is unguided (`ColliderProjectile`); a missile is guided (`HomingProjectile`).
- Sprite sheets and their Aseprite sources: `<team>_<unit>_<animation>`, with the animation names from `Unit.STATE_*` (`idle`, `move`, `attack`, `die`).
- Audio streams: `<who>_<event>`, e.g. `red_heavy_laser_fire`, `blue_light_death`. Shared sounds have no team prefix.
- To rename or move many files, use `tools/rename.py` with a list like `tools/renames.txt`, run with the editor closed. Run it without `--apply` first to see a dry run.

### Autoloads
- `Game`: scene flow (main menu, tutorial and level menus, starting and restarting levels) and run state (`player_data`, `current_level_data`, `is_tutorial`).
- `Config`: global balance knobs (damage, speed and cooldown variance, targeting noise, and so on).
- `Sound`: a pooled `AudioStreamPlayer2D` system. Call `Sound.play_at(stream, pos, priority)`.

### Data-driven design
Most content is `Resource` subclasses edited as `.tres` files in the inspector:
- `Placeable` is the base for anything the player can place. It holds cost, size and display info. Its subclasses are `UnitData` (spawns a `Unit`) and `ProjectileData` (launches a `Projectile`). Placing one increases its `current_cost` by `cost_increase`.
- `PlayerData` holds the player's placeables, budget and team. `TeamData` holds the team id, colours and collision layer/mask.
- `LevelData` holds the planet (`PlanetData`), enemies (`LevelEnemies` → a list of `EnemyPlacement`, e.g. `RadialEnemies`), the player data and a budget override.
- `TargetData` holds max hp, team, an `Armor` and target-type flags. `Armor` holds per-`Weapon.DamageType` damage multipliers (missing entries count as 1.0) and is shared between units of the same armour class.

### Units and combat
- `Targetable` (a `Node2D`) is the base for anything that can be hit. It has hp, team and a `TargetType` bitflag, gets its armour from its `TargetData`, and emits the `damaged` and `died` signals. `Unit` and `Planet` both extend it.
- `Unit` is built from a `UnitData`. It duplicates its behaviour resources per instance (strategy pattern):
  - `MovementBehaviour`: `ShipMovement`, `OrbitMovement`, `GroundMovement` (attached to the planet surface) and `ShipOrbitMovement`.
  - `TargetingBehaviour`: `InRangeTargeting` and `NoTargeting`. The default target choice prefers the weapon's `preferred_targets` first, then picks the nearest target, with distance scaled by damage effectiveness.
  - `Weapon`: `DirectWeapon` (instant `Payload`) and `ProjectileWeapon` (fires `ProjectileData`). `shield_pen` controls how many shield layers it can shoot through.
  - `UnitBody` is the visual and hurtbox scene. It drives animation states (`idle`, `move`, `attack`, `die`), and its `attack_hit` signal is what actually fires the weapon.
- `Payload` applies damage: its damage times the target armour's multiplier for its damage type. Weapons have a `damage_type` (`GUN`, `CANNON`, `MISSILE`, `ROCKET`, `DROPPOD`).
- `Planet` has layered shields (`ShieldData`), each optionally tied to a generator unit. The outer shield takes damage before the planet itself. Breaking a shield emits `shield_broken`, which affects targeting and ground units. Destroying the planet means victory.
- Projectiles: `ColliderProjectile` (straight line, hits via an `Area2D` hurtbox) and `HomingProjectile`.

### Levels and UI
- The level scene's setup script loads `LevelData` from `Game` (or uses its exported default), spawns the planet and enemies, sets up the `PlayerPlacer` and adds the pause menu and victory popup.
- `PlayerPlacer` handles the placement indicator, budget and selection (left click places, Tab or the number keys select). `PlacementUI` and `UnitPreview` show the options.
- Tutorials are hand-built level scenes loaded through `Game.load_tutorial_level`.
- New levels are made by duplicating `_level_template.tres` (it has the default planet set up). Nothing references it, which is intentional, so don't delete it.

## Checking scripts

Godot 4.6.2 is at `C:/Program Files/Godot/Godot_v4.6.2-stable_win64_console.exe` (the console build, so output reaches the terminal). Other versions sit in the same folder; use 4.6.2. From `godot-source/`:
- Check that the whole project compiles: `"C:/Program Files/Godot/Godot_v4.6.2-stable_win64_console.exe" --headless --path . --editor --quit`. This loads autoloads, so it shows the real first error. Scripts depend on each other in cycles (e.g. `Armor` → `Weapon` → targeting → `Targetable`), so one parse error makes many others fail with "Failed to compile depended scripts" or "Could not find X in the current scope". Look for the first `Parse Error` in the output, not the last symptom.
- Parse/type-check one script: `"C:/Program Files/Godot/Godot_v4.6.2-stable_win64_console.exe" --headless --path . --check-only --script res://path/to/file.gd`. This mode doesn't register autoloads, so "Identifier not found: Game/Config/Sound" errors there are expected. Any script that depends on one using an autoload also fails here, so for most scripts use the whole-project check above.
- Check for broken file references, e.g. after moving or renaming files (from the repo root): `python tools/check_paths.py`. It also compares against the last commit and flags external resources that became embedded (`EMBEDDED`), which happens when the editor loses a reference during a rename.
- Scripts preload by UID (`preload("uid://...")  # file_name.tscn`), so moving files in the editor doesn't break them.
- Smoke-test a scene: `"C:/Program Files/Godot/Godot_v4.6.2-stable_win64_console.exe" --headless --path . res://path/to/scene.tscn --quit-after 600`. Leak messages at exit are normal with `--quit-after`.
