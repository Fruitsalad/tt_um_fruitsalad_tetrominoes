## How it works

This is a tiny version of Tetris. In Tetris, pieces fall onto the playing field and you control where they land. You lose when your tower of pieces reaches the top of the screen. Fill every tile of a row to clear that row and stave off defeat. The game starts off slow, but gradually speeds up (although in the online VGA simulator the game is always pretty slow due to the low framerate).

![Gameplay image](img1.png)

## How to test

You can play the game with either the `ui_in` pins or using the [Gamepad PMOD](https://github.com/psychogenic/gamepad-pmod) ([store link](https://store.tinytapeout.com/products/Gamepad-Pmod-board-p741891425)).

|   ui_in    |  Gamepad  |   Purpose   |
|------------|-----------|-------------|
| `ui_in[7]` | `Start`   | Start the game, pause or unpause, reset after a game over  |
| `ui_in[0]` | `Left`    | Move piece left |
| `ui_in[1]` | `Right`   | Move piece right | 
| `ui_in[2]` | `Up`, `A` | Rotate piece clockwise |
| `ui_in[3]` | `Down`    | Move piece down |

## External hardware

- [TinyVGA PMOD](https://github.com/mole99/tiny-vga)
- [Gamepad PMOD](https://github.com/psychogenic/gamepad-pmod) (optional)