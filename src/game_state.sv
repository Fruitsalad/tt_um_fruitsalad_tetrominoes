`ifndef GAME_H
`define GAME_H



/*
 * UNCOMMENT THIS LINE if you are trying to run this in the online simulator:
 */
//`define SIM



module BoardRam (
  input wire clk,
  input wire is_writing,
  input wire [4:0] write_address,
  input wire [9:0] write_data,
  input wire [4:0] read_address,
  output wire [9:0] read_data
);
  reg [9:0] write_data_stable;
  always @(posedge clk) begin
    write_data_stable <= write_data;
  end

  reg [9:0] mem [0:19];

  genvar i;
  generate
    for (i = 0; i < 20; i += 1) begin : row
      wire is_writing_row = (is_writing && write_address == i);
      wire gated_clock;

      `ifndef SIM
        // By default we use the clockgate standard cell.
        sg13g2_lgcp_1 clockgate (.CLK(clk), .GATE(is_writing_row), .GCLK(gated_clock));
      `else
        // In a simulation we likely don't have a clockgate cell, so we simulate it.
        reg clockgate_sim;
        always_latch
          if (!clk)
            clockgate_sim = is_writing_row;
        assign gated_clock = (clk && clockgate_sim);
      `endif

      always_latch begin
        if (gated_clock)
          mem[i] = write_data_stable;
      end
    end
  endgenerate
  
  assign read_data = mem[read_address];
endmodule


module GameState import Globals::*; (
  input wire clk,
  input wire reset_n,
  input wire [9:0] frame,
  input wire left,
  input wire right,
  input wire up,
  input wire down,
  input wire start,
  // Gameplay is processed during vsync.
  input wire vsync,
  input wire [8:0] random_seed,
  // We need to know which Y coordinate is being drawn so that
  // we can have the right row loaded at the right time.
  input wire [4:0] visuals_board_y,
  // When we're drawing the next piece, we transmit the piece
  // information of next_piece instead of the current piece.
  // (That being: piece_width, piece_height and piece_squares)
  input wire is_drawing_next_piece,
  output reg [3:0] piece_width,
  output reg [3:0] piece_height,
  output reg [5:0] piece_squares,
  output X piece_x,
  output Y piece_y,
  output wire game_over,
  output reg [6:0] level,
  output reg [15:0] score,
  output reg [15:0] high_score,
  output wire [9:0] visuals_row
);
  typedef reg [1:0] Rotation;
  typedef reg [2:0] Piece;
  typedef reg [3:0] Procedure;

  localparam Piece PIECE_O = 0;
  localparam Piece PIECE_I = 1;
  localparam Piece PIECE_T = 2;
  localparam Piece PIECE_S = 3;
  localparam Piece PIECE_Z = 4;
  localparam Piece PIECE_L = 5;
  localparam Piece PIECE_J = 6;
  localparam Piece PIECE_INVALID = 7;

  localparam Procedure PROC_NONE = 0;
  localparam Procedure PROC_FALLING = 1;
  localparam Procedure PROC_MOVING = 2;  // Sideways movement
  localparam Procedure PROC_ROTATING = 3;
  localparam Procedure PROC_LANDING = 4;
  localparam Procedure PROC_WAITING = 5;  // Waiting for the next frame
  localparam Procedure PROC_CLEARING_ROWS = 6;
  localparam Procedure PROC_GAMEOVER = 7;
  localparam Procedure PROC_GAMESTART = 8;
  localparam Procedure PROC_PAUSED = 9;
  localparam Procedure PROC_NEXT_PIECE = 10;
  localparam Procedure PROC_RESETTING = 11;

  `ifdef FPS
  localparam FRAME_RATE = `FPS;
  `else
  localparam FRAME_RATE = 60;
  `endif

  localparam RAW_SPEED_0 = (48 * FRAME_RATE) / 60;
  localparam RAW_SPEED_1 = (43 * FRAME_RATE) / 60;
  localparam RAW_SPEED_2 = (38 * FRAME_RATE) / 60;
  localparam RAW_SPEED_3 = (33 * FRAME_RATE) / 60;
  localparam RAW_SPEED_4 = (28 * FRAME_RATE) / 60;
  localparam RAW_SPEED_5 = (23 * FRAME_RATE) / 60;
  localparam RAW_SPEED_6 = (18 * FRAME_RATE) / 60;
  localparam RAW_SPEED_7 = (13 * FRAME_RATE) / 60;
  localparam RAW_SPEED_8 = (8 * FRAME_RATE) / 60;
  localparam RAW_SPEED_9 = (6 * FRAME_RATE) / 60;
  localparam RAW_SPEED_10 = (5 * FRAME_RATE) / 60;
  localparam RAW_SPEED_11 = (4 * FRAME_RATE) / 60;
  localparam RAW_SPEED_12 = (3 * FRAME_RATE) / 60;
  localparam RAW_SPEED_13 = (2 * FRAME_RATE) / 60;

  localparam SPEED_0 = (RAW_SPEED_0 == 0 ? 1 : RAW_SPEED_0);
  localparam SPEED_1 = (RAW_SPEED_1 == 0 ? 1 : RAW_SPEED_1);
  localparam SPEED_2 = (RAW_SPEED_2 == 0 ? 1 : RAW_SPEED_2);
  localparam SPEED_3 = (RAW_SPEED_3 == 0 ? 1 : RAW_SPEED_3);
  localparam SPEED_4 = (RAW_SPEED_4 == 0 ? 1 : RAW_SPEED_4);
  localparam SPEED_5 = (RAW_SPEED_5 == 0 ? 1 : RAW_SPEED_5);
  localparam SPEED_6 = (RAW_SPEED_6 == 0 ? 1 : RAW_SPEED_6);
  localparam SPEED_7 = (RAW_SPEED_7 == 0 ? 1 : RAW_SPEED_7);
  localparam SPEED_8 = (RAW_SPEED_8 == 0 ? 1 : RAW_SPEED_8);
  localparam SPEED_9 = (RAW_SPEED_9 == 0 ? 1 : RAW_SPEED_9);
  localparam SPEED_10 = (RAW_SPEED_10 == 0 ? 1 : RAW_SPEED_10);
  localparam SPEED_11 = (RAW_SPEED_11 == 0 ? 1 : RAW_SPEED_11);
  localparam SPEED_12 = (RAW_SPEED_12 == 0 ? 1 : RAW_SPEED_12);
  localparam SPEED_13 = (RAW_SPEED_13 == 0 ? 1 : RAW_SPEED_13);

  localparam HOLD_BITS = (FRAME_RATE > 30 ? 2 : 1);

  wire is_frame_start;


  // Game state

  Procedure procedure;
  Piece piece;
  Piece next_piece;
  Rotation rotation;
  assign game_over = (procedure == PROC_GAMEOVER);

  X piece_x_raw;
  Y piece_y_raw;
  reg piece_x_offset;  // Rotation offset
  reg piece_y_offset;
  assign piece_x = piece_x_raw + X'(piece_x_offset);
  assign piece_y = piece_y_raw + Y'(piece_y_offset);

  // Normally in Tetris you gain a level every ten rows.
  // Here it's every 8 rows because it requires less logic.
  reg [9:0] rows_cleared;
  wire [6:0] next_level = level + 1;
  assign level = rows_cleared[9:3];


  // PRNG (xorshift16)
  
  reg[15:0] random;
  reg[15:0] next_random;
  always @(*) begin
    next_random = random ^ (random << 7);
    next_random ^= next_random >> 9;
    next_random ^= next_random << 8;
  end


  // Inputs

  reg prev_left;
  reg prev_right;
  reg prev_up;
  reg prev_down;
  reg prev_start;
  wire is_left_press = (left && !prev_left);
  wire is_right_press = (right && !prev_right);
  wire is_up_press = (up && !prev_up);
  wire is_down_press = (down && !prev_down);
  wire is_start_press = (start && !prev_start);

  reg [HOLD_BITS-1:0] left_hold;
  reg [HOLD_BITS-1:0] right_hold;
  wire is_left_press_or_hold = (is_left_press || is_frame_start && left_hold == '1);
  wire is_right_press_or_hold = (is_right_press || is_frame_start && right_hold == '1);

  reg signed [1:0] queued_rotations;
  reg signed [3:0] queued_x_movement;
  reg is_start_press_pending;
  wire is_queued_movement_left = (queued_x_movement < 0);

  always @(posedge clk) begin
    prev_left <= left;
    prev_right <= right;
    prev_down <= down;
    prev_up <= up;
    prev_start <= start;
  end


  // Timing

  // Is frame start, is fall tick
  reg [5:0] fall_wait_duration;
  reg [5:0] fall_timer;
  wire is_fall_pending = (fall_timer >= fall_wait_duration);

  wire is_even_frame = frame[0];
  reg was_even_frame;
  assign is_frame_start = (is_even_frame != was_even_frame);

  always @(posedge clk) begin
    was_even_frame <= is_even_frame;
    if (is_frame_start) begin
      left_hold <= (left ? left_hold + 1 : 0);
      right_hold <= (right ? right_hold + 1 : 0);
    end else begin
      if (!left)
        left_hold <= 0; 
      if (!right)
        right_hold <= 0;
    end
  end
  always @(*) begin
    case (level)
      0: fall_wait_duration = SPEED_0;
      1: fall_wait_duration = SPEED_1;
      2: fall_wait_duration = SPEED_2;
      3: fall_wait_duration = SPEED_3;
      4: fall_wait_duration = SPEED_4;
      5: fall_wait_duration = SPEED_5;
      6: fall_wait_duration = SPEED_6;
      7: fall_wait_duration = SPEED_7;
      8: fall_wait_duration = SPEED_8;
      9: fall_wait_duration = SPEED_9;
      10, 11, 12: fall_wait_duration = SPEED_10;
      13, 14, 15: fall_wait_duration = SPEED_11;
      16, 17, 18: fall_wait_duration = SPEED_12;
      default: fall_wait_duration = SPEED_13;
    endcase
    if (down)
      fall_wait_duration = 1;
  end


  // Piece squares, offset and size

  wire [1:0] next_rotation = rotation + 1;

  wire [2:0] proc_piece = (is_drawing_next_piece ? next_piece : piece);
  wire [1:0] proc_rotation = (
    procedure == PROC_ROTATING ? next_rotation :
    is_drawing_next_piece ? 0 : rotation
  );


  always @(*) begin
    piece_squares = 6'b001111;
    piece_width = 4'd3;
    piece_height = 4'd2;
    piece_x_offset = 0;
    piece_y_offset = 0;

    if (proc_piece == PIECE_O) begin
      piece_squares = 6'b001111;
      piece_width = 4'd2;
      piece_height = 4'd2;
    end else if (proc_piece == PIECE_I) begin
      piece_squares = 6'b001111; 
      piece_width = (proc_rotation[0] ? 4'd1 : 4'd4);
      piece_height = (proc_rotation[0] ? 4'd4 : 4'd1);
      piece_x_offset = proc_rotation[0];
      piece_y_offset = !proc_rotation[0];
    end else begin
      case (proc_piece)
        PIECE_T: piece_squares = 6'b111010;
        PIECE_S: piece_squares = 6'b110011;
        PIECE_Z: piece_squares = 6'b011110;
        PIECE_L: piece_squares = 6'b111001;
        PIECE_J: piece_squares = 6'b111100;
        default: ;
      endcase
      if (proc_rotation[0]) begin
        reg [3:0] temp;
        temp = piece_width;
        piece_width = piece_height;
        piece_height = temp;
      end
      case (proc_rotation)
        0: ;
        1: piece_squares = {piece_squares[2], piece_squares[5], piece_squares[1], piece_squares[4], piece_squares[0], piece_squares[3]};
        2: piece_squares = {piece_squares[0], piece_squares[1], piece_squares[2], piece_squares[3], piece_squares[4], piece_squares[5]};
        3: piece_squares = {piece_squares[3], piece_squares[0], piece_squares[4], piece_squares[1], piece_squares[5], piece_squares[2]};
      endcase
      if (proc_piece == PIECE_L || proc_piece == PIECE_J || proc_piece == PIECE_T) begin
        piece_x_offset = (proc_rotation == 1 ? 1 : 0);
        piece_y_offset = (proc_rotation == 2 ? 1 : 0);
      end else begin
        piece_x_offset = proc_rotation[0];
        piece_y_offset = !proc_rotation[0];
      end
    end
  end

  
  // The main logic
 
  wire [9:0] row_data;
  reg [9:0] row_data_write;
  reg [4:0] write_row;
  reg [4:0] read_row;
  reg is_writing_row;

  assign visuals_row = row_data;

  // Piece coordinate used by the current procedure.
  // (in case of falling this is one down, in case of sideways movement this is one to the left or right).
  X proc_x;
  Y proc_y;

  // local_x and local_y are used by various procedures to iterate through the squares of a piece.
  reg [3:0] local_x;
  reg [3:0] local_y;
  wire [3:0] next_local_x = local_x + 1;
  wire [3:0] next_local_y = local_y + 1;
  wire is_last_x = (next_local_x == piece_width);
  wire is_last_square = (is_last_x && next_local_y == piece_height);

  wire [$bits(X)-1:0] world_x = proc_x + X'(piece_x_offset) + X'(local_x);
  wire [$bits(Y)-1:0] world_y = proc_y + Y'(piece_y_offset) + Y'(local_y);

  // Used for collision primarily
  wire is_within_bounds = (world_x < WIDTH && (world_y < HEIGHT || world_y > HEIGHT + 4));
  wire piece_has_square = piece_squares[3'(local_x + local_y * piece_width)];
  wire board_has_square = row_data[world_x];

  // Used for clearing rows. The row proc_y is the destination.
  wire [4:0] source_row = proc_y - 5'(proc_x);
  wire source_row_exists = (source_row < HEIGHT);
  wire is_source_row_full = (source_row_exists && &row_data);

  wire is_proc_iterating_through_piece_squares =
    (procedure == PROC_FALLING || procedure == PROC_LANDING || procedure == PROC_MOVING || procedure == PROC_ROTATING);
  
  BoardRam board (
    .clk,
    .is_writing(is_writing_row),
    .write_address(write_row),
    .write_data(row_data_write),
    .read_address(read_row),
    .read_data(row_data)
  );

  always @(*) begin
    read_row = world_y;
    is_writing_row = 0;
    write_row = 0;
    row_data_write = 0;
    case (procedure)
      PROC_LANDING: begin
        is_writing_row = piece_has_square;
        write_row = world_y;
        row_data_write = row_data | (10'd1 << world_x);
      end
      PROC_RESETTING: begin
        is_writing_row = 1;
        write_row = proc_y;
        row_data_write = 0;
      end
      PROC_CLEARING_ROWS: begin
        is_writing_row = 1;
        write_row = proc_y;
        read_row = source_row;
        row_data_write = (source_row_exists ? row_data : '0);
      end
      PROC_WAITING, PROC_GAMEOVER, PROC_PAUSED, PROC_GAMESTART: begin
        // Note: When the board is being drawn we should always be in one of these
        // procedures. (Keep in mind that the board is in the center of the screen)
        read_row = visuals_board_y;
      end
      default: ;
    endcase
  end

  always @(posedge clk or negedge reset_n) begin
    if (!reset_n) begin
      // Reset
      piece <= PIECE_O;
      next_piece <= PIECE_INVALID;
      procedure <= PROC_RESETTING;
      piece_x_raw <= X'(4);
      piece_y_raw <= 0;
      proc_x <= 0;
      proc_y <= 0;
      local_x <= 0;
      local_y <= 0;
      rotation <= 0;
      rows_cleared <= 0;
      score <= 0;
      high_score <= 100;
      queued_x_movement <= 0;
      queued_rotations <= 0;
      is_start_press_pending <= 0;
      random <= 0;
      fall_timer <= 0;

    end else begin
      if (is_frame_start && !is_fall_pending)
        fall_timer <= fall_timer + 1;

      // Input queueing
      if (is_left_press_or_hold && queued_x_movement != -7)
        queued_x_movement <= queued_x_movement - 1;
      else if (is_right_press_or_hold && queued_x_movement != 7)
        queued_x_movement <= queued_x_movement + 1;
      if (is_up_press && queued_rotations != 3)
        queued_rotations <= queued_rotations + 1;
      if (is_start_press)
        is_start_press_pending <= 1;

      // Procedures
      if (is_proc_iterating_through_piece_squares) begin
        if (is_last_x) begin
          local_x <= 0;
          local_y <= local_y + 1;
        end else
          local_x <= local_x + 1;
      end

      case (procedure)
        PROC_WAITING: begin
          if (is_frame_start)
            procedure <= PROC_NONE;
        end
        PROC_NONE: begin
          local_x <= 0;
          local_y <= 0;
          proc_x <= piece_x_raw;
          proc_y <= piece_y_raw;

          if (vsync) begin
            procedure <= PROC_WAITING;
          end else if (is_start_press_pending) begin
            procedure <= PROC_PAUSED;
            is_start_press_pending <= 0;
          end else if (is_fall_pending) begin
            procedure <= PROC_FALLING;
            proc_y <= piece_y_raw + 1;
            fall_timer <= 0;
          end else if (queued_x_movement != 0) begin
            if (is_queued_movement_left) begin
              procedure <= PROC_MOVING;
              proc_x <= piece_x_raw - 1;
              queued_x_movement <= queued_x_movement + 1;
            end else if (!is_queued_movement_left) begin
              procedure <= PROC_MOVING;
              proc_x <= piece_x_raw + 1;
              queued_x_movement <= queued_x_movement - 1;
            end else begin
              queued_x_movement <= 0;
            end
          end else if (queued_rotations != 0) begin
            procedure <= PROC_ROTATING;
            queued_rotations <= queued_rotations - 1;
          end
        end
        PROC_FALLING: begin
          if (piece_has_square && board_has_square || piece_y + piece_height == HEIGHT) begin
            procedure <= PROC_LANDING;
            local_x <= 0;
            local_y <= 0;
            proc_x <= piece_x_raw;
            proc_y <= piece_y_raw;
          end else if (is_last_square) begin
            procedure <= PROC_NONE;
            piece_y_raw <= piece_y_raw + 1;
          end
        end
        PROC_LANDING: begin
          if (piece_has_square && board_has_square)
            procedure <= PROC_GAMEOVER;
          else if (is_last_square) begin
            procedure <= PROC_CLEARING_ROWS;
            proc_x <= 0;
            proc_y <= HEIGHT - 1;
          end 
        end
        PROC_MOVING: begin
          if (piece_has_square && board_has_square || !is_within_bounds)
            procedure <= PROC_NONE;  // We collided: Cancel the movement.
          else if (is_last_square) begin
            procedure <= PROC_NONE;
            piece_x_raw <= proc_x;
          end
        end
        PROC_ROTATING: begin
          if (piece_has_square && board_has_square || !is_within_bounds)
            procedure <= PROC_NONE;  // We collided: Cancel the rotation.
          else if (is_last_square) begin
            procedure <= PROC_NONE;
            rotation <= next_rotation;
          end
        end
        PROC_CLEARING_ROWS: begin
          // PROC_CLEARING_ROWS uses proc_y to keep track of the current row
          // that we're checking and proc_x for the amount of full rows so far.
          if (is_source_row_full)
            proc_x <= proc_x + 1;
          else begin
            proc_y <= proc_y - 1;

            if (proc_y == 0) begin
              case (proc_x)
                0: ;
                1: score <= score + 4 * 16'(next_level);
                2: score <= score + 10 * 16'(next_level);
                3: score <= score + 30 * 16'(next_level);
                default: score <= score + 120 * 16'(next_level);
              endcase
              rows_cleared <= rows_cleared + 10'(proc_x);
              procedure <= PROC_NEXT_PIECE;
            end
          end
        end
        PROC_PAUSED: begin
          if (is_start_press_pending) begin
            procedure <= PROC_NONE;
            is_start_press_pending <= 0;
          end
        end
        PROC_NEXT_PIECE: begin
          reg[2:0] random_piece;
          random_piece = random[2:0];
          random <= next_random;
          if (random_piece != PIECE_INVALID && random_piece != next_piece) begin
            if (next_piece != PIECE_INVALID)
              procedure <= PROC_NONE;
            piece <= next_piece;
            next_piece <= random_piece;
            piece_x_raw <= X'(next_piece == PIECE_I ? 3 : 4);
            piece_y_raw <= 0 - 1; 
            rotation <= '0;
          end
        end
        PROC_RESETTING: begin
          if (proc_y == HEIGHT) begin
            procedure <= PROC_GAMESTART;
            rows_cleared <= 0;
            score <= 0;
            queued_x_movement <= 0;
            queued_rotations <= 0;
            is_start_press_pending <= 0;
            fall_timer <= 0;
            piece <= PIECE_O;
            piece_x_raw <= X'(4);
            piece_y_raw <= 0;
          end
          proc_y <= proc_y + 1;
        end
        PROC_GAMESTART: begin
          if (is_start_press_pending) begin
            procedure <= PROC_NEXT_PIECE;
            next_piece <= PIECE_INVALID;
            is_start_press_pending <= 0;
            random <= {7'b1101001, random_seed};
          end
        end
        PROC_GAMEOVER: begin
          if (is_start_press_pending && is_frame_start) begin
            procedure <= PROC_RESETTING;
            proc_y <= 0;
            if (score > high_score)
              high_score <= score;
          end
        end
        default ;
      endcase
    end
  end

  wire _dismiss_unused = &{left, right, up, down, is_up_press, is_down_press, frame};
endmodule


`endif
