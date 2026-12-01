# Tensura

An original anime-inspired dark fantasy action RPG. The game follows a mysterious being that begins as a slime and gradually unlocks a humanoid form, new abilities and further evolutions.

## Direction

- **Visual style:** Anime-inspired 3D dark fantasy
- **World:** Semi-open world with large regions connected by travel
- **Starting form:** Slime
- **Transformation:** Unlock and switch to a youthful humanoid form
- **Gameplay:** Third-person exploration, jumping, magical skills, enemies and collectible essence
- **Progression:** Essence, levels, health growth and monster evolution
- **Story:** Original fantasy mystery; not an adaptation of an existing anime

## Engine

Godot 4.7.2 baseline, Mobile renderer, landscape orientation.

## Current playable prototype

The first playable milestone currently includes:
- A procedural island with beach, ocean, trees, rocks and an ancient platform
- Third-person player movement and camera
- Slime and humanoid placeholder forms with a form-switch action
- Mobile on-screen joystick, camera swipe, jump, skill and form buttons
- Wild slime enemies with health and close-range contact damage
- Magical essence pickups, XP-style level progression and health increases
- Keyboard support for desktop testing

All character and environment meshes are temporary procedural placeholders. Final rigged character models, proper animations, polished terrain, sound and story content are future milestones. Runtime testing in the Godot editor is still required.

## Controls

### Android touch
- Left joystick: Move
- Swipe on the right side: Rotate camera
- Jump: Jump
- Skill: Area magic attack
- Form: Switch slime/humanoid form

### Keyboard
- WASD / Arrow keys: Move
- Space: Jump
- F: Skill
- Q: Switch form
- Mouse: Camera

## Run

Open the project folder in Godot 4.7.2 or newer and run the main scene.

## Project structure

- `project.godot` — project and mobile renderer settings
- `scenes/main.tscn` — main entry scene
- `scripts/main.gd` — island, enemies, pickups and HUD setup
- `scripts/player.gd` — movement, camera, forms, skills and progression
- `scripts/touch_controls.gd` — mobile touch controls
- `scripts/enemy.gd` — wild slime enemy behavior
- `scripts/essence.gd` — collectible essence behavior
