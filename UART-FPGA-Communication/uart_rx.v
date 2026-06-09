module uart_rx #(
parameter CLK_FREQ=50_000_000,
parameter BAUD_RATE=9600
)
(
input wire clk,
input wire reset_n,
input  wire rx,
output reg [7:0] data,
output reg valid,
output reg parity_err
);

localparam TICKS=CLK_FREQ/BAUD_RATE;
localparam HALF_TICKS=TICKS/2;

parameter IDLE=0;
parameter START=1;
parameter DATA=2;
parameter PARITY=3;
parameter STOP=4;

reg [2:0] state=IDLE;
reg [12:0] baud_cnt=0;
reg [2:0] bit_idx=0;
reg [7:0] shift_reg=0;
reg parity=0;

reg rx_r1, rx_r2;
always @(posedge clk) begin
rx_r1<=rx;
rx_r2<=rx_r1;
end

always @(posedge clk) begin

valid <= 0;

if (!reset_n)
begin
state<=IDLE;
baud_cnt<=0;
end

else case (state)


IDLE: begin
if (rx_r2==0)
begin
baud_cnt<=0;
state<=START;
end
end


START: begin
if (baud_cnt==HALF_TICKS-1)
begin
baud_cnt<=0;
bit_idx<=0;
parity<=1;
state<=DATA;
end else
baud_cnt<=baud_cnt+1;
end


DATA: begin
if (baud_cnt==TICKS-1)
begin
baud_cnt<=0;
shift_reg[bit_idx]<=rx_r2;
parity<=parity^rx_r2;
if (bit_idx==7)
state<=PARITY;
else
bit_idx<=bit_idx+1;
end else
baud_cnt<=baud_cnt+1;
end


PARITY: begin
if (baud_cnt==TICKS-1)
begin
baud_cnt<=0;
if (parity!=rx_r2) begin
parity_err<=1;
end
state<=STOP;
end else
baud_cnt<=baud_cnt+1;
end


STOP: begin
if (baud_cnt==TICKS-1)
begin
baud_cnt<=0;
if (rx_r2==1) begin
data<=shift_reg;
valid<=1;
end
state<=IDLE;
end else
baud_cnt<=baud_cnt+1;
end
endcase
end

endmodule