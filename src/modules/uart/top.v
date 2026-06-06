
// 
// Module: impl_top
// 
// Notes:
// - Top level module to be used in an implementation.
// - To be used in conjunction with the constraints/defaults.xdc file.
// - Ports can be (un)commented depending on whether they are being used.
// - The constraints file contains a complete list of the available ports
//   including the chipkit/Arduino pins.
//

module top (
input               clk     ,
input   wire        uart_rxd, // UART Recieve pin.
output  wire        uart_txd // UART transmit pin.
);

// Clock frequency in hertz.
parameter CLK_HZ = 25000000;
parameter BIT_RATE =   115200;
parameter PAYLOAD_BITS = 8;

wire [PAYLOAD_BITS-1:0]  uart_rx_data;
wire        uart_rx_valid;
wire        uart_rx_break;

wire        uart_tx_busy;
wire [PAYLOAD_BITS-1:0]  uart_tx_data;
wire        uart_tx_en;


// ------------------------------------------------------------------------- 

assign uart_tx_data = uart_rx_data;
assign uart_tx_en   = uart_rx_valid;

reg						rst_n = 1 			;
reg			[5:0]		cnt_500ns = 0 		;
reg						cnt_500ns_en = 1 	;

always @(posedge clk) begin
	if (cnt_500ns == 0 && cnt_500ns_en == 1) begin
		cnt_500ns <= cnt_500ns + 1;
	end
	else if (cnt_500ns == 5 && cnt_500ns_en == 1) begin
		cnt_500ns <= cnt_500ns + 1;
		rst_n <= 0;
	end
	else if (cnt_500ns < 10 && cnt_500ns_en == 1) begin
		cnt_500ns <= cnt_500ns + 1;
	end
	else if (cnt_500ns == 10 && cnt_500ns_en == 1) begin
		cnt_500ns <= cnt_500ns + 1;
		rst_n <= 1;
		cnt_500ns_en <= 0;
	end
end


// ------------------------------------------------------------------------- 

//
// UART RX
uart_rx #(
.BIT_RATE(BIT_RATE),
.PAYLOAD_BITS(PAYLOAD_BITS),
.CLK_HZ  (CLK_HZ  )
) i_uart_rx(
.clk          (clk          ), // Top level system clock input.
.resetn       (rst_n         ), // Asynchronous active low reset.
.uart_rxd     (uart_rxd     ), // UART Recieve pin.
.uart_rx_en   (1'b1         ), // Recieve enable
.uart_rx_break(uart_rx_break), // Did we get a BREAK message?
.uart_rx_valid(uart_rx_valid), // Valid data recieved and available.
.uart_rx_data (uart_rx_data )  // The recieved data.
);

//
// UART Transmitter module.
//
uart_tx #(
.BIT_RATE(BIT_RATE),
.PAYLOAD_BITS(PAYLOAD_BITS),
.CLK_HZ  (CLK_HZ  )
) i_uart_tx(
.clk          (clk          ),
.resetn       (rst_n         ),
.uart_txd     (uart_txd     ),
.uart_tx_en   (uart_tx_en   ),
.uart_tx_busy (uart_tx_busy ),
.uart_tx_data (uart_tx_data ) 
);


endmodule