# Disaster Survival

A 3D survival game built with Godot and GDScript. Navigate the world, collect supplies and complete objectives while disasters unfold.

## Features

- Fire, flood, earthquake and meteor disaster systems
- First-person movement, health and stamina
- Inventory, supply pickups and safe zones
- Objectives, rounds and scoring
- HUD, pause menu, victory and game-over scenes
- Save and high-score management

## Getting started

1. Install Godot 4.7 (the project is configured for Forward Plus).
2. Clone this repository.
3. In Godot, choose **Import** and select the repository's `project.godot`.
4. Open the project and press **F6** for the current scene or **F5** for the main project.

## Controls

| Action | Input |
| --- | --- |
| Move | W A S D |
| Look | Mouse |
| Sprint | Shift |
| Jump | Space |
| Interact | E |
| Pause | Esc |

## Project structure

- `autoloads/` — shared game, disaster, audio, objective, round, save and score managers
- `scenes/` — menus, player, gameplay, HUD and end screens
- `scripts/` — disaster behavior, player systems, gameplay and UI
- `project.godot` — engine settings and input mappings

Keep the `.gd.uid` and `.import` metadata files with their corresponding resources when moving files.
