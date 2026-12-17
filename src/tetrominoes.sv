/*
 * Tiny Tapeout Tetrominoes
 *
 * If you're running this in the online VGA simulator, you should enable
 * the gamepad controls.
 *
 * Controls:
 *  - ui_in[7], start: Start the game, pause or unpause, reset after a game over
 *  - ui_in[0], left: Move piece left
 *  - ui_in[1], right: Move piece right 
 *  - ui_in[2], up, A: Rotate piece clockwise
 *  - ui_in[3], down: Move piece down
 */


`default_nettype none


module Tetrominoes import Globals::*; (
  input  wire [7:0] ui_in,    // Dedicated inputs
  output wire [7:0] uo_out,   // Dedicated outputs
  input  wire [7:0] uio_in,   // IOs: Input path
  output wire [7:0] uio_out,  // IOs: Output path
  output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
  input  wire       ena,      // always 1 when the design is powered, so you can ignore it
  input  wire       clk,      // clock
  input  wire       rst_n     // reset_n - low to reset
);
  reg [1:0] reset_sync;
  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) reset_sync <= 2'b00;
    else reset_sync <= {reset_sync[0], 1'b1};
  end
  wire reset_n = reset_sync[1];

  wire hsync, vsync, display_on;
  wire [1:0] r, g, b;
  wire [9:0] x, y;
  VgaSync vga_sync(.clk, .reset_n, .hsync, .vsync, .display_on, .hpos(x), .vpos(y));

  wire up, down, left, right, button_a, button_b, button_x, button_y, button_l, button_r, select, start, is_present;
  GamePad gamepad(
    .clk, .rst_n(reset_n), .pmod_data(ui_in[6]), .pmod_clk(ui_in[5]), .pmod_latch(ui_in[4]),
    .up, .down, .left, .right, .start, .select, .is_present, .a(button_a), .b(button_b), .x(button_x), .y(button_y),
    .l(button_l), .r(button_r)
  );

  reg prev_vsync;
  reg [9:0] frame;

  always @(posedge clk or negedge reset_n) begin
    if (!reset_n) begin
      prev_vsync <= 1;
      frame <= 0;
    end else begin
      prev_vsync <= vsync;
      if (!vsync && prev_vsync)
        frame <= frame + 1;
    end
  end

  wire [$bits(X)-1:0] piece_x;
  wire [$bits(Y)-1:0] piece_y;
  wire [3:0] piece_width, piece_height;
  wire [5:0] piece_squares;
  wire game_over;
  wire [6:0] level;
  wire [15:0] score;
  wire [15:0] high_score;
  wire [4:0] visuals_board_y;
  wire [9:0] visuals_row;
  wire is_drawing_next_piece;
  GameState game_state(
    .clk, .reset_n, .frame, .vsync,
    .left(left || ui_in[0]),
    .right(right || ui_in[1]),
    .up(up || button_a || ui_in[2]),
    .down(down || ui_in[3]),
    .start(start || ui_in[7]),
    .piece_width, .piece_height, .piece_squares, .piece_x, .piece_y, .game_over, .level, .score,
    .random_seed(x[8:0] ^ frame[8:0]), .visuals_board_y, .visuals_row,
    .is_drawing_next_piece, .high_score
  );
  GameVisuals game_visuals(
    .clk, .reset_n, .x, .y, .r, .g, .b, .frame, .piece_x, .piece_y, .piece_width, .piece_height, .piece_squares,
    .game_over, .level, .score, .visuals_board_y, .visuals_row, .is_drawing_next_piece, .high_score
  );
  
  wire _dismiss_unused = &{
    ena, ui_in, uio_in,
    button_b, button_x, button_y, button_l, button_r,
    select, is_present
  };

  assign uo_out = {
    hsync,
    display_on & b[0],
    display_on & g[0],
    display_on & r[0],
    vsync,
    display_on & b[1],
    display_on & g[1],
    display_on & r[1]
  };
  assign uio_out = 0;
  assign uio_oe  = 0;
endmodule
