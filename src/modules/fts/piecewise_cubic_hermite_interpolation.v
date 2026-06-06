// Piecewise Cubic Hermite InterPolation(pchip)
module pchip(DO, DI0, DI00, DI1, DI11, N, clk, rst_n);
  parameter DW = 16;  // Data width
  parameter P = 5;    // Precision

  output reg signed [DW-1:0] DO;
  input wire signed [DW-1:0] DI0, DI00, DI1, DI11;
  input wire [P-1:0] N;
  input wire clk, rst_n;

  // Internal signals
  reg signed [DW-1:0] m0, m1;  // Slopes at DI0 and DI1
  reg signed [DW+P-1:0] t;     // Normalized interpolation position
  reg signed [DW+P-1:0] t2, t3; // t^2 and t^3
  reg signed [DW+P-1:0] h00, h10, h01, h11; // Hermite basis functions
  reg signed [DW+P-1:0] result; // Intermediate result

  // Calculate slopes (derivatives)
  always @(*) begin
    m0 = DI00;  // Slope at DI0 (provided as input)
    m1 = DI11;  // Slope at DI1 (provided as input)
  end

  // Normalize N to t = N / 2^P
  always @(*) begin
    t = N << (DW - P);  // t = N / 2^P (scaled to fixed-point)
  end

  // Calculate t^2 and t^3
  always @(*) begin
    t2 = (t * t) >>> (DW - 1);  // t^2 (fixed-point scaling)
    t3 = (t2 * t) >>> (DW - 1); // t^3 (fixed-point scaling)
  end

  // Calculate Hermite basis functions
  always @(*) begin
    h00 = ((2 * t3) - (3 * t2) + (1 << (DW + P - 1))) >>> (DW - 1); // h00(t)
    h10 = ((-2 * t3) + (3 * t2)) >>> (DW - 1);                      // h10(t)
    h01 = ((t3) - (2 * t2) + t) >>> (DW - 1);                       // h01(t)
    h11 = ((t3) - (t2)) >>> (DW - 1);                               // h11(t)
  end

  // Calculate the interpolated value
  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      DO <= 0;
    end else begin
      result = (h00 * DI0 + h10 * DI1 + h01 * m0 + h11 * m1) >>> (DW + P - 1);
      DO <= result[DW-1:0];  // Truncate to DW bits
    end
  end

endmodule
