![](../../workflows/gds/badge.svg) ![](../../workflows/docs/badge.svg) ![](../../workflows/test/badge.svg) ![](../../workflows/fpga/badge.svg)

# Tiny Tapeout Tetrominoes

This is a tiny version of Tetris that fits into a 1x2 IHP Tiny Tapeout tile. It is designed to play almost the same as NES Tetris, with the basic game mechanics, levels, speed and scoring all being very close to NES Tetris.

![Gameplay screenshot](docs/img1.png)

This project was handwritten (for those who care), although the latch-based RAM was an AI suggestion that I wouldn't have come up with myself.

## Controls
You can play this game either with the `ui_in` pins or with the [Gamepad PMOD](https://github.com/psychogenic/gamepad-pmod) ([store link](https://store.tinytapeout.com/products/Gamepad-Pmod-board-p741891425)).

|   ui_in    |  Gamepad  |   Purpose   |
|------------|-----------|-------------|
| `ui_in[7]` | `Start`   | Start the game, pause or unpause, reset after a game over  |
| `ui_in[0]` | `Left`    | Move piece left |
| `ui_in[1]` | `Right`   | Move piece right | 
| `ui_in[2]` | `Up`, `A` | Rotate piece clockwise |
| `ui_in[3]` | `Down`    | Move piece down |

## User interface

| Number | Position | Size |
|--------|----------|------|
| Level  | Bottom left | Big |
| Score  | Bottom right | Big |
| High score | Bottom center | Small |

![Gameplay screenshot](docs/img2.png)

<small>This screenshot is from playing at a very low framerate, from before I adjusted the game speed to the simulator's framerate. I'm not actually that good at Tetris :(</small>

