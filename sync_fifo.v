`timescale 1ns/1ps
module sync_fifo #(parameter integer WIDTH=8, DEPTH=8)(
 input wire clk, rst_n, wr_en, rd_en,
 input wire [WIDTH-1:0] din,
 output reg [WIDTH-1:0] dout,
 output wire full, empty
);
 function integer clog2;
  input integer value;
  integer i;
  begin
   value=value-1;
   for(i=0; value>0; i=i+1) value=value>>1;
   clog2=(i==0)?1:i;
  end
 endfunction
 localparam integer AW=clog2(DEPTH), PW=AW+1;
 reg [WIDTH-1:0] mem[0:DEPTH-1];
 reg [PW-1:0] wr_ptr, rd_ptr;
 wire do_read, do_write;
 assign empty=(wr_ptr==rd_ptr);
 assign full=(wr_ptr[PW-1]!=rd_ptr[PW-1]) &&
             (wr_ptr[AW-1:0]==rd_ptr[AW-1:0]);
 // Full FIFO can accept a replacement write when a read occurs too.
 assign do_read=rd_en && !empty;
 assign do_write=wr_en && (!full || do_read);
 always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
   wr_ptr<={PW{1'b0}}; rd_ptr<={PW{1'b0}}; dout<={WIDTH{1'b0}};
  end else begin
   if(do_write) begin
    mem[wr_ptr[AW-1:0]]<=din;
    wr_ptr<=wr_ptr+1'b1;
   end
   if(do_read) begin
    dout<=mem[rd_ptr[AW-1:0]];
    rd_ptr<=rd_ptr+1'b1;
   end
  end
 end
`ifndef SYNTHESIS
 initial if(DEPTH<2 || ((DEPTH & (DEPTH-1))!=0)) begin
  $display("ERROR: DEPTH must be a power of two and >= 2"); $finish;
 end
`endif
endmodule
