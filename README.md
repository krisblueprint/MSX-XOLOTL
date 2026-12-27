# The Mask of Xolotl

A puzzle platform game for **MSX2**, written in Z80 assembly, in the spirit of the great MSX
adventures of the 1980s.

![Title screen](docs/title.png)

Mexico, 1926. Archeologist Vera has found a lost temple deep in the jungle. As she steps inside,
the sun goes dark: Xolotl, the dog god, has stolen the light. Four gods guard the four sun stones.
Wear their masks, use their powers and bring back the sun.

- Five worlds with 53 rooms, connected by one temple
- Four masks, each with its own power
- Puzzles with blocks, plates, levers, keys, rising air and ghost walls
- Eight kinds of enemies and five gods to beat
- Music for every world, a story, an ending and passwords

## Screenshots

| | |
|---|---|
| ![Jungle Gate](docs/jungle-gate.png) | ![Temple hall](docs/temple-hall.png) |
| ![Serpent World](docs/serpent-world.png) | ![Sky Temple](docs/sky-temple.png) |
| ![World of Death](docs/world-of-death.png) | ![Sun Sanctum](docs/sun-sanctum.png) |
| ![The jaguar god](docs/boss-jaguar.png) | ![The winged serpent](docs/boss-winged-serpent.png) |

## Playing

Download [`xolotl.rom`](xolotl.rom), a 256 KB cartridge image with the **ASCII8** mapper. It needs an
MSX2 with 128 KB of video memory. The version number is shown on the title screen.

| Where | How |
|---|---|
| openMSX | `openmsx -machine C-BIOS_MSX2 -cart xolotl.rom`, or use your own MSX2 machine |
| WebMSX | drop the file on the screen |
| Other emulators | insert it as a cartridge; choose the ASCII8 mapper if you are asked |
| Real MSX2 | a flash cartridge that supports the ASCII8 mapper (not tested yet) |

### Controls

| Key | Joystick | Action |
|---|---|---|
| Cursor left / right | left / right | walk |
| Cursor up | up | climb, enter a door, read a tablet |
| Cursor down | down | duck, climb down; with jump: drop through a thin platform |
| Space | A | jump |
| M, N, Z or X | B | whip |
| 1 2 3 4 | | wear a mask; the same key takes it off |
| Shift | up + B | next mask |
| Esc or F1 | | pause; shows your password, R restarts the room |

### The masks

| Mask | Power |
|---|---|
| Jaguar | climbs scratched walls: walk into them and hold up |
| Serpent | crawls through low tunnels: hold down and walk |
| Bird | glides and rides rising air: hold jump |
| Death | walks through blue stone, but falls through blue floors and cannot use the whip |

Each world hides a golden idol that opens the door of its god. A jade gem in every world makes your
life bar longer. The password keeps your masks, sun stones and gems; keys and idols must be found again.

## Building

You need [sjasmplus](https://github.com/z00m128/sjasmplus) and
[zx0](https://github.com/einar-saukas/ZX0) on the PATH, and Python 3 with Pillow:

    pip install pillow
    python3 tools/build.py

The result is `build/xolotl.rom`.

| Path | Contents |
|---|---|
| `src/main.asm` | start-up, main loop, game events |
| `src/player.asm` | Vera: movement, collisions, masks, whip |
| `src/room.asm` | rooms, items, gates, blocks, animated tiles |
| `src/enemy.asm`, `src/boss.asm` | enemies, projectiles, gods |
| `src/vdp.asm`, `src/sprites.asm`, `src/hud.asm` | V9938 command queue, sprites, status panel and text |
| `src/sound.asm` | interrupt, input, PSG music and effects |
| `src/title.asm` | title, password, story, ending |
| `tools/levels.py` | all rooms as text maps: the easiest place to change the game |
| `tools/draw.py`, `tools/art.py`, `tools/scenes_title.py` | all pictures, tiles and sprites |
| `tools/music.py` | all tunes and sound effects |

## Testing

- `tools/solver.cpp` plays the game with the real Z80 code to find a route to the ending. To compile
  it, get [kosarev/z80](https://github.com/kosarev/z80) and run
  `g++ -O3 -std=c++17 -I<path to z80> tools/solver.cpp -o build/solver`.
- `tools/reach.py` and `tools/trapcheck.py` use the solver to look for platforms that are too high
  and rooms without a way out.
- `tools/replay.py`, `tools/bossbot.py`, `tools/soak.py`, `tools/speed.py`, `tools/pitbot.py` and
  `tools/tour.py` run the game in openMSX on Linux (they need `xvfb-run`).

The game was tested in openMSX (MSX2 at 50 and 60 Hz, MSX2+) and in WebMSX 6.0.

## About this project

This game was fully AI-generated: code, graphics, music, rooms and texts. Any resemblance to other
games is coincidental.

## License

[MIT](LICENSE), copyright (c) 2026 krisblueprint. The game includes the ZX0 decompressor by Einar
Saukas and Urusergi under the BSD 3-Clause License; see [NOTICE](NOTICE).
