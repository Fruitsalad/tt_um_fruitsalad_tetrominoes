

module U8ToDecimal(
  input wire clk,
  input wire reset_n,
  input wire rerun,
  input reg [7:0] number,
  output reg [3:0] digits [0:2]
);
  localparam BITS = 8+4*3;
  reg [3:0] remaining;
  reg [BITS-1:0] buffer;
  reg [3:0] new_digits [0:2];

  always @(*) begin
    for (int i = 0; i < 3; i += 1) begin
      digits[i] = buffer[8+i*4 +: 4];
      new_digits[i] = (digits[i] > 4 ? digits[i] + 3 : digits[i]);
    end
  end

  wire [BITS-1:0] new_buffer = {new_digits[2], new_digits[1], new_digits[0], buffer[7:0]} << 1;

  always @(posedge clk or negedge reset_n) begin
    if (!reset_n) begin
      buffer <= 0;
      remaining <= 0;
    end else if (rerun) begin
      buffer <= BITS'(number);
      remaining <= 8;
    end else if (remaining != 0) begin
      buffer <= new_buffer;
      remaining <= remaining - 1;
    end
  end
endmodule


module U16ToDecimal(
  input wire clk,
  input wire reset_n,
  input wire rerun,
  input reg [15:0] number,
  output reg [3:0] digits [0:4]
);
  localparam BITS = 16+4*5;
  reg [4:0] remaining;
  reg [BITS-1:0] buffer;
  reg [3:0] new_digits [0:4];

  always @(*) begin
    for (int i = 0; i < 5; i += 1) begin
      digits[i] = buffer[16+i*4 +: 4];
      new_digits[i] = (digits[i] > 4 ? digits[i] + 3 : digits[i]);
    end
  end

  wire [BITS-1:0] new_buffer = {new_digits[4], new_digits[3], new_digits[2], new_digits[1], new_digits[0], buffer[15:0]} << 1;

  always @(posedge clk or negedge reset_n) begin
    if (!reset_n) begin
      buffer <= 0;
      remaining <= 0;
    end else if (rerun) begin
      buffer <= BITS'(number);
      remaining <= 16;
    end else if (remaining != 0) begin
      buffer <= new_buffer;
      remaining <= remaining - 1;
    end
  end
endmodule

