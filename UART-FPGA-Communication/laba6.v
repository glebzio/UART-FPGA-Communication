module laba6
(
input wire CLOCK_50,
input wire [1:0] KEY,
input wire [3:0] SW,
output wire [7:0] LED,
output wire UART_TX,
input wire UART_RX,
output wire [1:0] STATUS_LED
);

reg k0_r1, k0_r2, k1_r1, k1_r2;
wire key0_press=(k0_r2==1 && k0_r1==0);
wire key1_press=(k1_r2==1 && k1_r1==0); 

always @(posedge CLOCK_50) begin
k0_r1<=~KEY[0]; k0_r2<=k0_r1;
k1_r1<=~KEY[1]; k1_r2<=k1_r1;
end

parameter IN_LOW=0;
parameter IN_HIGH=1;
parameter WAIT=2;

reg [1:0] state=IN_LOW;
reg [7:0] tx_data=0;
reg [3:0] temp=0;
reg tx_start=0;
wire tx_busy;

always @(posedge CLOCK_50) begin
tx_start<=0;

if (key1_press) begin
state<=IN_LOW;
tx_data<=0;
temp<=0;
end
else case (state)

IN_LOW: if (key0_press) begin
temp<=SW;
state<=IN_HIGH;
end

IN_HIGH: if (key0_press) begin
tx_data<={SW, temp};
state<=WAIT;
end

WAIT: if (!tx_busy) begin
tx_start<=1;
state<=IN_LOW;
end
endcase
end

uart_tx #
(
    .CLK_FREQ  (50_000_000),
    .BAUD_RATE (9600)
) u_tx 
(
    .clk (CLOCK_50),
    .reset_n (~key1_press),
    .start (tx_start),
    .data (tx_data),
    .tx (UART_TX),
    .busy (tx_busy)
);

wire [7:0] rx_data;
wire rx_valid;
wire rx_parity_err;

uart_rx #
(
    .CLK_FREQ (50_000_000),
    .BAUD_RATE (9600)
) u_rx 
(
    .clk (CLOCK_50),
    .reset_n (~key1_press),
    .rx (UART_RX),
    .data (rx_data),
    .valid (rx_valid),
    .parity_err (rx_parity_err)
);

reg [7:0] led_reg=0;
reg parity_reg=0;

always @(posedge CLOCK_50) begin
if (key1_press) begin
led_reg<=0;
parity_reg<=0;
end
else if (rx_valid) begin
led_reg<=rx_data;
parity_reg<=rx_parity_err;
end
end
assign LED=led_reg;
assign STATUS_LED={tx_busy, parity_reg};
endmodule