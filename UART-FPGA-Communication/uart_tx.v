module uart_tx #(
parameter CLK_FREQ=50_000_000,
parameter BAUD_RATE=9600
)
(
input wire clk,
input wire reset_n,
input wire start,
input wire [7:0] data,
output reg tx,
output reg busy
);

localparam TICKS=CLK_FREQ/BAUD_RATE;// 50_000_000/9600=5208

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

always @(posedge clk) begin

if (!reset_n) begin
state<=IDLE;
tx<=1;
busy<=0;
baud_cnt<=0;
end

else case (state)


IDLE: begin
tx<=1;
busy<=0;
if (start) 
begin
shift_reg<=data;
parity<=1;
baud_cnt<=0;
busy<=1;
state<=START;
end
end


START: begin
tx<=0;
if (baud_cnt==TICKS-1) 
begin
baud_cnt<=0;
bit_idx<=0;
state<=DATA;
end else
baud_cnt<=baud_cnt+1;
end


DATA: begin
tx<=shift_reg[0];
parity<=^data;
if (baud_cnt==TICKS-1) begin
baud_cnt<=0;
shift_reg<=shift_reg>>1;
if (bit_idx==7)
begin
state<=PARITY;
end else begin
bit_idx<=bit_idx+1;
end
end else
baud_cnt<=baud_cnt+1;
end

PARITY: begin
tx<=parity;
if (baud_cnt==TICKS-1) 
begin
baud_cnt<=0;
state<=STOP;
end else
baud_cnt<=baud_cnt+1;
end


STOP: begin
tx<=1;
if (baud_cnt==TICKS-1) begin
baud_cnt<=0;
state<=IDLE;
end else
baud_cnt<=baud_cnt+1;
end
endcase
end

endmodule