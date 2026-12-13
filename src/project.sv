/*
 * Copyright (c) 2024 Uri Shaked
 * SPDX-License-Identifier: Apache-2.0
 */
 
`default_nettype none


module tt_um_fruitsalad_tetrominoes import Globals::*; (
  input  wire [7:0] ui_in,    // Dedicated inputs
  output wire [7:0] uo_out,   // Dedicated outputs
  input  wire [7:0] uio_in,   // IOs: Input path
  output wire [7:0] uio_out,  // IOs: Output path
  output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
  input  wire       ena,      // always 1 when the design is powered, so you can ignore it
  input  wire       clk,      // clock
  input  wire       rst_n     // reset_n - low to reset
);
  wire reset = ~rst_n;

  wire hsync, vsync, display_on;
  wire [1:0] r, g, b;
  wire [9:0] x, y;
  VgaSync vga_sync(.clk, .reset, .hsync, .vsync, .display_on, .hpos(x), .vpos(y));

  wire up, down, left, right, button_a, button_b, button_x, button_y, button_l, button_r, select, start, is_present;
  GamePad gamepad(
    .clk, .rst_n, .pmod_data(ui_in[6]), .pmod_clk(ui_in[5]), .pmod_latch(ui_in[4]),
    .up, .down, .left, .right, .start, .select, .is_present, .a(button_a), .b(button_b), .x(button_x), .y(button_y),
    .l(button_l), .r(button_r)
  );

  reg prev_vsync;
  reg [9:0] frame;

  always @(posedge clk) begin
    prev_vsync <= vsync;
    if (~rst_n) begin
      frame <= 0;
    end else if (!vsync && prev_vsync) begin
      frame <= frame + 1;
    end
  end

  wire [HEIGHT-1:0] board [0:WIDTH-1];
  wire [$bits(X)-1:0] piece_x;
  wire [$bits(Y)-1:0] piece_y;
  wire [3:0] piece_width, piece_height;
  wire [5:0] piece_squares;
  wire game_over;
  wire [7:0] level;
  wire [15:0] score;
  GameState game_state(
    .clk, .reset, .frame, .vsync, .left, .right, .up, .down, .start,
    .board, .piece_width, .piece_height, .piece_squares, .piece_x, .piece_y, .game_over, .level, .score,
    .random_seed(x[8:0] ^ frame[8:0])
  );
  GameVisuals game_visuals(
    .clk, .board, .x, .y, .r, .g, .b, .frame, .piece_x, .piece_y, .piece_width, .piece_height, .piece_squares,
    .game_over, .level, .score
  );
  

  // Suppress unused signals warning
  wire _unused_ok_ = &{
    ena, ui_in, uio_in,
    button_a, button_b, button_x, button_y, button_l, button_r,
    select, start, is_present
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
