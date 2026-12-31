`timescale 1ns/1ps
module tb_sync_fifo;
 localparam WIDTH=8, DEPTH=4;
 reg clk=0; always #5 clk=~clk;
 reg rst_n, wr_en, rd_en;
 reg [WIDTH-1:0] din;
 wire [WIDTH-1:0] dout;
 wire full, empty;
 integer errors;
 sync_fifo #(.WIDTH(WIDTH),.DEPTH(DEPTH)) dut(
  .clk(clk),.rst_n(rst_n),.wr_en(wr_en),.rd_en(rd_en),
  .din(din),.dout(dout),.full(full),.empty(empty)
 );
 task step; begin @(posedge clk); #1; end endtask
 task push; input [7:0] v; begin
  @(negedge clk); din=v; wr_en=1; rd_en=0; step;
  @(negedge clk); wr_en=0;
 end endtask
 task pop_expect; input [7:0] v; begin
  @(negedge clk); wr_en=0; rd_en=1; step;
  if(dout!==v) begin $display("ERROR expected %h got %h",v,dout); errors=errors+1; end
  @(negedge clk); rd_en=0;
 end endtask
 initial begin
  $dumpfile("fifo_wave.vcd"); $dumpvars(0,tb_sync_fifo);
  rst_n=0; wr_en=0; rd_en=0; din=0; errors=0;
  repeat(2) step;
  @(negedge clk); rst_n=1; step;
  if(!empty || full) begin $display("ERROR reset flags"); errors=errors+1; end

  // Fill to full, then check blocked write while full.
  push(8'h11); push(8'h22); push(8'h33); push(8'h44);
  if(!full) begin $display("ERROR fill-to-full"); errors=errors+1; end
  @(negedge clk); din=8'hEE; wr_en=1; rd_en=0; step;
  @(negedge clk); wr_en=0;
  if(!full) begin $display("ERROR full write changed occupancy"); errors=errors+1; end

  // Full simultaneous read/write: return old head and append replacement.
  @(negedge clk); din=8'h55; wr_en=1; rd_en=1; step;
  if(dout!==8'h11) begin $display("ERROR full simultaneous read"); errors=errors+1; end
  @(negedge clk); wr_en=0; rd_en=0;
  if(!full) begin $display("ERROR full simultaneous occupancy"); errors=errors+1; end
  pop_expect(8'h22); pop_expect(8'h33); pop_expect(8'h44); pop_expect(8'h55);
  if(!empty) begin $display("ERROR drain-to-empty"); errors=errors+1; end

  // Empty simultaneous R/W blocks read but accepts write (no bypass).
  @(negedge clk); din=8'hA1; wr_en=1; rd_en=1; step;
  if(dout!==8'h55) begin $display("ERROR empty read was not blocked"); errors=errors+1; end
  @(negedge clk); wr_en=0; rd_en=0;
  pop_expect(8'hA1);

  // Simultaneous read/write at partial occupancy.
  push(8'hB1); push(8'hB2);
  @(negedge clk); din=8'hB3; wr_en=1; rd_en=1; step;
  if(dout!==8'hB1) begin $display("ERROR partial simultaneous read"); errors=errors+1; end
  @(negedge clk); wr_en=0; rd_en=0;
  pop_expect(8'hB2); pop_expect(8'hB3);

  if(errors==0) $display("PASS: all synchronous FIFO directed tests passed");
  else $display("FAIL: %0d test(s) failed",errors);
  #10; $finish;
 end
endmodule
