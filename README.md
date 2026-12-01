# Tensura

An original anime-style dark fantasy action RPG.

## Current direction

- **Visuals:** 3D anime-inspired presentation
- **World:** Semi-open world with large regions connected by travel
- **Combat:** Real-time action combat, dodging, combos and supernatural abilities
- **Progression:** XP and levels, skill growth, monster ability absorption and visual evolution
- **Story:** Original fantasy mystery; not an adaptation of an existing anime

## Engine

Godot 4.7.2 baseline, using the Mobile renderer.

## Current prototype

The first foundation commit contains a simple 3D island blockout, lighting, a temporary player capsule, third-person camera and keyboard movement. Placeholder geometry will be replaced as the art direction and assets are developed.

## Run

Open this folder in Godot 4.7.2 or newer, then press **F6/F5** to run the main scene.

## Project structure

- `project.godot` — engine and project settings
- `scenes/main.tscn` — main entry scene
- `scripts/main.gd` — prototype world setup
- `scripts/player.gd` — temporary third-person player controller
