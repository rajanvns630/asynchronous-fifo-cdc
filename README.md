# Parameterized Synchronous FIFO

## Included files
- `sync_fifo.v`: parameterized synchronous FIFO RTL.
- `tb_sync_fifo.v`: directed self-checking testbench.
- `fifo_wave.gtkw`: GTKWave signal layout template.

## Parameters
`WIDTH` is the word width (default 8). `DEPTH` is the number of entries
(default 8); it must be a power of two and at least 2. The testbench uses
WIDTH=8 and DEPTH=4.

## FIFO flags and extra pointer bit
The read and write pointers are `log2(DEPTH)+1` bits. Their lower bits
address memory; the extra most-significant bit changes on wraparound.
- Empty: `wr_ptr == rd_ptr`.
- Full: extra bits differ while lower address bits match.

The extra bit distinguishes full from empty when both address pointers
have the same lower bits.

## Simultaneous operations
- Partial occupancy: read and write are both accepted.
- Full: a read and replacement write are accepted together; `dout` receives
  the old head item and the new item is stored at the freed location.
- Empty: simultaneous read/write accepts the write but blocks the read.
  There is no fall-through/bypass; the item can be read on a later cycle.
- Write-only while full and read-only while empty are ignored.

`dout` is registered and updates only on an accepted read. Reset is active-low
and asynchronous. The memory array itself is not reset.

## Run with Icarus Verilog
```bash
iverilog -g2012 -o fifo_sim sync_fifo.v tb_sync_fifo.v
vvp fifo_sim
```
The testbench generates `fifo_wave.vcd`. Expected final message:
`PASS: all synchronous FIFO directed tests passed`

## View waveform
```bash
gtkwave fifo_wave.vcd fifo_wave.gtkw
```
Inspect `clk`, `rst_n`, `wr_en`, `rd_en`, `din`, `dout`, `full`, `empty`,
`dut.wr_ptr`, `dut.rd_ptr`, `dut.do_write`, and `dut.do_read`.

## EDA Playground
1. Visit https://www.edaplayground.com/.
2. Put `sync_fifo.v` in the Design pane and `tb_sync_fifo.v` in the Testbench pane.
3. Choose a simulator supporting Verilog/SystemVerilog and enable waveform output.
4. Run, check the PASS message, then open EPWave.

This is a registered-read FIFO, not a first-word-fall-through FIFO.
