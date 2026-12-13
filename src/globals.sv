
package Globals;
  localparam SCREEN_WIDTH = 640;
  localparam SCREEN_HEIGHT = 480;
  localparam WIDTH = 10;
  localparam HEIGHT = 20;

  typedef reg [$clog2(WIDTH)-1:0] X;
  typedef reg [$clog2(HEIGHT)-1:0] Y;
  typedef reg [HEIGHT-1:0] Column;
endpackage
