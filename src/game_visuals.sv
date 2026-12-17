`ifndef GAME_VISUALS_H
`define GAME_VISUALS_H

module GameVisuals import Globals::*; (
  input wire clk,
  input wire reset_n,
  input wire [9:0] x,
  input wire [9:0] y,
  input wire [9:0] frame,
  input wire [$bits(X)-1:0] piece_x,
  input wire [$bits(Y)-1:0] piece_y,
  input wire [3:0] piece_width,
  input wire [3:0] piece_height,
  input wire [5:0] piece_squares,
  input wire game_over,
  input wire [6:0] level,
  input wire [15:0] score,
  input wire [15:0] high_score,
  input wire [9:0] visuals_row,
  output wire [4:0] visuals_board_y,
  output wire is_drawing_next_piece,
  output reg [1:0] r,
  output reg [1:0] g,
  output reg [1:0] b
);
  localparam TILE_WIDTH = 16;
  localparam TEXT_AREA_HEIGHT = 48;
  localparam BOARD_WIDTH_PX = WIDTH * TILE_WIDTH;
  localparam BOARD_HEIGHT_PX = HEIGHT * TILE_WIDTH;
  localparam BOARD_X = (SCREEN_WIDTH - BOARD_WIDTH_PX) / 2;
  localparam BOARD_Y = (SCREEN_HEIGHT - BOARD_HEIGHT_PX - TEXT_AREA_HEIGHT/2) / 2;
  localparam OUTLINE_WIDTH = 5;
  localparam OUTLINE_MARGIN = 3;
  localparam OUTLINE_AREA_WIDTH = BOARD_WIDTH_PX + 2 * OUTLINE_WIDTH + 2 * OUTLINE_MARGIN;
  localparam OUTLINE_AREA_HEIGHT = BOARD_HEIGHT_PX + 2 * OUTLINE_WIDTH + 2 * OUTLINE_MARGIN;
  localparam TEXT_X = BOARD_X + 2;
  localparam TEXT_Y = BOARD_Y + BOARD_HEIGHT_PX + 20;
  localparam TEXT_AREA_WIDTH = BOARD_WIDTH_PX;
  localparam NEXT_PIECE_X = 12;
  localparam NEXT_PIECE_Y = 2;

  `ifdef FPS
  localparam FRAME_RATE = `FPS;
  `else
  localparam FRAME_RATE = 60;
  `endif
  // The background should scroll at about four pixels per second
  localparam RAW_BG_SCROLL_START_BIT = $clog2(FRAME_RATE) / 4;
  localparam BG_SCROLL_START_BIT = (RAW_BG_SCROLL_START_BIT > 8 ? 0 : RAW_BG_SCROLL_START_BIT);


  // Board, outline and next_piece
  // `next_piece` is integrated somewhat hackily: When we're drawing to the right
  // of the board we swap out some variables with hardcoded values for next_piece.

  wire [9:0] world_x = x - BOARD_X;
  wire [9:0] world_y = y - BOARD_Y;
  wire [9:0] outline_x = world_x + OUTLINE_WIDTH + OUTLINE_MARGIN;
  wire [9:0] outline_y = world_y + OUTLINE_WIDTH + OUTLINE_MARGIN;

  wire [9:0] bg = x + (y >> 2) + 10'(frame[9:BG_SCROLL_START_BIT]);

  wire [3:0] within_tile_x = world_x[3:0];
  wire [3:0] within_tile_y = world_y[3:0];
  wire [2:0] within_tile_x_dist = within_tile_x[2:0] ^ {3{within_tile_x[3]}};  // min(x, 15-x)
  wire [2:0] within_tile_y_dist = within_tile_y[2:0] ^ {3{within_tile_y[3]}};  // min(x, 15-x)
  wire [2:0] within_tile_p = (within_tile_x_dist < within_tile_y_dist ? within_tile_x_dist : within_tile_y_dist);

  wire is_board_area = (world_x[9:8] == 0 && world_y[9] == 0);

  wire is_within_outline_area = (outline_x < OUTLINE_AREA_WIDTH && outline_y < OUTLINE_AREA_HEIGHT);
  wire is_outline = (is_within_outline_area
    && (outline_x < OUTLINE_WIDTH || outline_y < OUTLINE_WIDTH
        || outline_x >= OUTLINE_AREA_WIDTH - OUTLINE_WIDTH || outline_y >= OUTLINE_AREA_HEIGHT - OUTLINE_WIDTH));
  wire is_outline2 = (!is_outline && is_within_outline_area
    && (outline_x < OUTLINE_WIDTH + 1 || outline_y < OUTLINE_WIDTH + 1
        || outline_x >= OUTLINE_AREA_WIDTH - OUTLINE_WIDTH - 1 || outline_y >= OUTLINE_AREA_HEIGHT - OUTLINE_WIDTH - 1));
  
  wire [3:0] tile_x = world_x[7:4];
  wire [4:0] tile_y = world_y[8:4];

  assign is_drawing_next_piece = (is_board_area && tile_x >= NEXT_PIECE_X);
  assign visuals_board_y = tile_y;

  wire [3:0] piece_local_x = tile_x - (is_drawing_next_piece ? NEXT_PIECE_X : piece_x);
  wire [4:0] piece_local_y = tile_y - (is_drawing_next_piece ? NEXT_PIECE_Y : piece_y);

  reg [2:0] piece_square_index;
  always @(*) begin 
    piece_square_index = 5;
    case (piece_width)
      1: piece_square_index = 3'(piece_local_y);
      2: piece_square_index = 3'(piece_local_x) + 3'd2*3'(piece_local_y);
      3: piece_square_index = 3'(piece_local_x) + 3'd3*3'(piece_local_y);
      4: piece_square_index = 3'(piece_local_x);
      default: ;
    endcase
  end
  wire is_within_piece_bounds = ((is_board_area || is_drawing_next_piece) && piece_local_x < piece_width && piece_local_y < 5'(piece_height));
  wire is_piece_square = (is_within_piece_bounds && piece_squares[piece_square_index]);

  wire is_filled = (is_board_area && visuals_row[tile_x]);
  wire is_filled_line = (within_tile_p[1] && !within_tile_p[2]);


  // Text

  wire [9:0] text_local_x = x - TEXT_X;
  wire [9:0] text_local_y = y - TEXT_Y;
  wire is_high_score_area = (text_local_y > 30);
  wire is_in_text_area = (text_local_x < TEXT_AREA_WIDTH && text_local_y < TEXT_AREA_HEIGHT);
  wire [5:0] text_px_x = (is_high_score_area ? text_local_x[6:1] - 12 : text_local_x[7:2]);
  wire [3:0] text_px_y = (is_high_score_area ? text_local_y[4:1] : text_local_y[5:2]);
  wire [3:0] digit_x = text_px_x[5:2];
  wire [1:0] glyph_local_x = text_px_x[1:0];
  wire [2:0] glyph_local_y = text_px_y[2:0];

  // We first calculate the level digits and store them, then the score digits.
  // The double dabble circuit is somewhat large so it's better to have only one.
  wire should_recalc_level_digits = (x == 0 && y == 0);
  wire should_recalc_score_digits = (x == 0 && y == 1);
  wire should_recalc_high_score_digits = (x == 0 && y == TEXT_Y + 32);
  wire should_recalc_digits = (
    should_recalc_level_digits
    || should_recalc_score_digits
    || should_recalc_high_score_digits
  );

  reg [3:0] level_digits [0:1];
  wire [3:0] digits [0:4];
  wire [15:0] current_number = (
    should_recalc_score_digits ? score :
    should_recalc_level_digits ? 16'(level) : high_score
  );
  U16ToDecimal decimal_converter(
    .clk, .reset_n, .rerun(should_recalc_digits),
    .number(current_number), .digits
  );

  always @(posedge clk) begin
    if (should_recalc_score_digits) begin
      level_digits[0] <= digits[0];
      level_digits[1] <= digits[1];
    end else if (should_recalc_high_score_digits) begin
      level_digits[0] <= 15;
      level_digits[1] <= 15;
    end
  end
    
  
  wire is_score_last_zero = (digit_x == 9);
  wire is_score_or_high_score = (digit_x >= 4 && digit_x < 9); 
  wire is_level = (digit_x < 2); 
  wire [3:0] digit = (
    is_score_last_zero ? '0 :
    is_score_or_high_score ? digits[4-5'(digit_x - 4'd4)] :
    is_level ? level_digits[1-5'(digit_x)] : '1
  );

  reg [14:0] glyph;
  always @(*) begin
    case (digit)
      0: glyph = 15'b111_101_101_101_111;
      1: glyph = 15'b111_010_010_011_010;
      2: glyph = 15'b111_001_111_100_111;
      3: glyph = 15'b111_100_111_100_111;
      4: glyph = 15'b100_100_111_101_101;
      5: glyph = 15'b111_100_111_001_111;
      6: glyph = 15'b111_101_111_001_111;
      7: glyph = 15'b100_100_100_100_111;
      8: glyph = 15'b111_101_111_101_111;
      9: glyph = 15'b111_100_111_101_111;
      default: glyph = 0;
    endcase
  end

  wire is_in_glyph = (is_in_text_area && glyph_local_x != 3 && glyph_local_y < 5);
  wire[3:0] glyph_px_index = 4'(glyph_local_x) + 4'(glyph_local_y) * 3;
  wire is_glyph_pixel = (is_in_glyph && glyph[glyph_px_index]);


  // Final color

  reg [1:0] color;
  reg [5:0] rgb;

  assign r = rgb[5:4];
  assign g = rgb[3:2];
  assign b = rgb[1:0];

  always @(*) begin
    color = 2'(bg[7]);
    rgb = 6'b000000;

    if (is_outline) begin
      color = 2;
    end else if (is_outline2) begin
      color = 3;
    end else if (is_piece_square && !is_drawing_next_piece) begin
      color = (is_filled_line ? 3 : (game_over ? 0 : 1));
    end else if (is_filled || (is_piece_square && is_drawing_next_piece))
      color = (is_filled_line ? (game_over ? 0 : 3) : (game_over ? 1 : 2));
    else if (is_glyph_pixel)
      color = 2;

    case (level[2:1])
      0: case (color)
        0: rgb = 6'b100001;
        1: rgb = 6'b000001;
        2: rgb = 6'b111001;
        3: rgb = 6'b111111;
      endcase
      1: case (color)
        0: rgb = 6'b100100;
        1: rgb = 6'b000001;
        2: rgb = 6'b111000;
        3: rgb = 6'b111111;
      endcase
      2: case (color)
        0: rgb = 6'b000100;
        1: rgb = 6'b000001;
        2: rgb = 6'b001010;
        3: rgb = 6'b111111;
      endcase
      3: case (color)
        0: rgb = 6'b010001;
        1: rgb = 6'b000001;
        2: rgb = 6'b110111;
        3: rgb = 6'b111111;
      endcase
    endcase
  end

  wire _dismiss_unused = &{within_tile_p, bg, text_px_y, frame};
endmodule

`endif
