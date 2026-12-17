/*
 * Tiny Tapeout Tetrominoes, a tiny Tetris clone.
 *
 * IF YOU ARE USING THE ONLINE SIMULATOR:
 *  - Uncomment the defines below, otherwise you'll get a compile error.
 *  - Enable gamepad controls
 *
 * Controls:
 *  - ui_in[7], start: Start the game, pause or unpause, reset after a game over
 *  - ui_in[0], left: Move piece left
 *  - ui_in[1], right: Move piece right 
 *  - ui_in[2], up, A: Rotate piece clockwise
 *  - ui_in[3], down: Move piece down
 *
 * User interface:
 *  - Level: Bottom left
 *  - Score: Bottom right
 *  - High score: Bottom center, small text
 *
 * Scoring:
 *  - Single row: 40 points
 *  - Two rows: 100 points
 *  - Three rows: 400 points
 *  - Four rows: 1200 points
 *  All scores are multiplied by the current level + 1
 *  (example: on level 11 clearing four rows gives 14400 points)
 */

`default_nettype none


/*
 * UNCOMMENT THE DEFINES BELOW IF YOU ARE RUNNING THIS IN A SIMULATOR.
 * Fill in your simulator's framerate in FPS -- it will adjust the gameplay timing.
 * The full framerate is 60 fps, but in a simulator 10 fps should play just fine.
 */
//`define SIM
//`define FPS 10



// This module is just a Verilog wrapper for the Tetrominoes module,
// which is SystemVerilog. Tiny Tapeout's Github actions don't fully
// support SystemVerilog, as far as I can tell.
module tt_um_fruitsalad_tetrominoes (
  input  wire [7:0] ui_in,    // Dedicated inputs
  output wire [7:0] uo_out,   // Dedicated outputs
  input  wire [7:0] uio_in,   // IOs: Input path
  output wire [7:0] uio_out,  // IOs: Output path
  output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
  input  wire       ena,      // always 1 when the design is powered, so you can ignore it
  input  wire       clk,      // clock
  input  wire       rst_n     // reset_n - low to reset
);
  Tetrominoes tetrominoes(.ui_in, .uo_out, .uio_in, .uio_out, .uio_oe, .ena, .clk, .rst_n);
endmodule
