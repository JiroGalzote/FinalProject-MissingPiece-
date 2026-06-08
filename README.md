# Missing Piece — Godot 4.6 Project

A 2D isometric puzzle-adventure game developed in Godot Engine 4.6.

## How to Open

1. Download and install **Godot Engine 4.6** from https://godotengine.org
2. Open Godot, click **Import**, and select the `project.godot` file in this folder
3. Press **F5** (or the Play button) to run the game

## Controls

| Key | Action |
|-----|--------|
| WASD / Arrow Keys | Move character |
| E | Examine / Interact with object |
| I | Open inventory |

## Project Structure

```
missing_piece_godot/
├── project.godot          ← Open this in Godot
├── icon.svg
├── scenes/
│   ├── Main.tscn          ← Root scene (start here)
│   ├── World.tscn         ← All 3 rooms + player
│   └── minigames/         ← Individual minigame scenes
├── scripts/
│   ├── GameManager.gd     ← Autoload: global state
│   ├── DialogueManager.gd ← Autoload: typewriter dialogue
│   ├── Main.gd            ← Root scene controller
│   ├── Player.gd          ← Player movement + interaction
│   ├── HUD.gd             ← Timer, piece counter, minimap
│   ├── InteractableObject.gd ← Base class for all objects
│   ├── MinigameOverlay.gd ← Manages minigame panels
│   ├── RoomManager.gd     ← Camera + room transitions
│   └── minigames/
│       ├── MGLaundry.gd
│       ├── MGCabinet.gd
│       ├── MGUnderBed.gd
│       ├── MGBookshelfBed.gd
│       ├── MGWardrobe.gd
│       ├── MGDesk.gd
│       ├── MGMirrorCab.gd
│       ├── MGBathtub.gd
│       ├── MGTowel.gd
│       ├── MGSink.gd
│       ├── MGSofa.gd
│       ├── MGTVCab.gd
│       ├── MGPortrait.gd
│       ├── MGBookshelfLiv.gd
│       └── MGCoffee.gd
├── assets/
│   ├── sprites/           ← Add your Aseprite pixel art here
│   ├── fonts/             ← Add Press Start 2P font here
│   └── audio/             ← Add SFX/music here
└── ui/                    ← UI theme resources
```

## Game Design

- **Level 1 — Bedroom**: 3 puzzle pieces (laundry, under bed, bookshelf)
- **Level 2 — Bathroom**: 4 puzzle pieces (mirror cabinet, bathtub, towel rack, sink)
- **Level 3 — Living Room**: 5 puzzle pieces (sofa, TV cabinet, portrait, bookshelf, coffee table)
- **Timer**: 30 minutes total
- **Art Style**: Black & white pixel art, Undertale-inspired

## Art Assets Needed (Aseprite)

Create sprites at 16x16 or 32x32 pixels in pure black and white:
- `player_idle.png`, `player_walk.png` (4-directional)
- `bed.png`, `wardrobe.png`, `bookshelf.png`, `desk.png`, `cabinet.png`, `laundry.png`
- `bathtub.png`, `toilet.png`, `sink.png`, `mirror_cab.png`, `towel_rack.png`
- `sofa.png`, `tv_cabinet.png`, `portrait.png`, `coffee_table.png`
- Tilemap: `floor_planks.png`, `wall.png`, `tiles_bath.png`

## Font

Download **Press Start 2P** from Google Fonts and place in `assets/fonts/`.
In Godot: Project → Project Settings → Theme → Default Font.

## Next Steps

1. Create sprites in Aseprite and import into `assets/sprites/`
2. Build out TileMaps for each room in `scenes/World.tscn`
3. Place InteractableObject nodes for each room object
4. Assign `object_id` to each node to match the piece host system
5. Add sound effects for interactions, piece found, door unlock
6. Polish UI with the Press Start 2P font and black/white theme
