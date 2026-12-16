/*
 * Tiny Tapeout Tetrominoes
 *
 * If you're running this in the online VGA simulator, you should enable
 * the gamepad controls.
 *
 * NOTE: To run this game in the online simulator, you have to uncomment
 *       a line in game_state.sv (near the top of the file). This project
 *       normally uses an IHP standard cell that isn't available in the
 *       simulator.
 *
 * Controls:
 *  - ui_in[7], start: Start the game, pause or unpause, reset after a game over
 *  - ui_in[0], left: Move piece left
 *  - ui_in[1], right: Move piece right 
 *  - ui_in[2], up, A: Rotate piece clockwise
 *  - ui_in[3], down: Move piece down
 */

`default_nettype none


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
