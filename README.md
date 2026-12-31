# Asynchronous FIFO with Clock Domain Crossing (CDC)

![Verilog](https://img.shields.io/badge/HDL-Verilog-blue)
![Project](https://img.shields.io/badge/Project-VLSI-orange)
![Week](https://img.shields.io/badge/Week%2001-Completed-brightgreen)
![Simulation](https://img.shields.io/badge/Simulation-PASS-brightgreen)

## Project Overview

This project focuses on the RTL design and functional verification of an Asynchronous FIFO with Clock Domain Crossing using Verilog HDL.

The project is divided into four development milestones, starting with a single-clock Synchronous FIFO and progressing toward a dual-clock Asynchronous FIFO.

Developed as part of **Altrion Winter Cohort 01**.

## Project Roadmap

| Week | Milestone | Status |
|------|-----------|--------|
| Week 01 | Synchronous FIFO Design | Completed |
| Week 02 | CDC Building Blocks | Upcoming |
| Week 03 | Asynchronous FIFO Design | Upcoming |
| Week 04 | Verification and Sign-off | Upcoming |

# Week 01 - Parameterized Synchronous FIFO

## Objective

To design and verify a parameterized Synchronous FIFO that maintains First In, First Out data ordering using a single clock, read/write pointers, and full/empty status flags.

## Key Features

- Parameterized data width and FIFO depth
- Single-clock architecture
- Circular memory buffer
- Independent read and write pointers
- Extra pointer bit for wrap-around detection
- Full and empty flag generation
- Simultaneous read and write operations
- Overflow and underflow prevention
- Registered data output
- Directed self-checking testbench

## Architecture

```text
                 +--------------------------+
     din ------->|                          |-------> dout
   wr_en ------->|       FIFO Memory        |-------> full
   rd_en ------->|                          |-------> empty
                 |   Write Pointer          |
     clk ------->|   Read Pointer           |
   rst_n ------->|   Control Logic          |
                 +--------------------------+
```

## Design Parameters

| Parameter | Default Value | Simulation Value |
|-----------|---------------|------------------|
| WIDTH | 8 bits | 8 bits |
| DEPTH | 8 entries | 4 entries |

FIFO depth must be a power of two and at least 2.

## Input and Output Ports

| Signal | Direction | Description |
|--------|-----------|-------------|
| clk | Input | Common system clock |
| rst_n | Input | Active-low asynchronous reset |
| wr_en | Input | Write enable |
| rd_en | Input | Read enable |
| din | Input | Input data |
| dout | Output | Registered output data |
| full | Output | FIFO full status |
| empty | Output | FIFO empty status |

## Extra Pointer Bit Technique

The read and write pointers use one additional bit beyond the memory address width.

For DEPTH = 4:

- Address width = 2 bits
- Pointer width = 3 bits

The lower pointer bits address the memory, while the most significant bit tracks wrap-around.

### Empty Condition

The FIFO is empty when the complete read and write pointers are equal.

### Full Condition

The FIFO is full when the lower address bits are equal and the extra pointer bits are different.

This technique distinguishes full and empty conditions without requiring a separate occupancy counter.

## Simultaneous Read and Write Operations

| FIFO Condition | Behavior |
|----------------|----------|
| Partially Filled | Both read and write accepted |
| Full | Read and replacement write accepted together |
| Empty | Write accepted, read blocked |
| Write-only when full | Write blocked |
| Read-only when empty | Read blocked |

When a full FIFO accepts simultaneous read and write requests, the oldest data is returned and the incoming data replaces the freed entry.

This is a registered-read FIFO without first-word fall-through or bypass.

## Verification Strategy

A directed self-checking testbench was developed to verify the FIFO functionality.

### Test Scenarios

| Test Scenario | Result |
|---------------|--------|
| Reset and initial flags | PASS |
| Fill-to-full | PASS |
| Write when full | PASS |
| Simultaneous read/write when full | PASS |
| FIFO data ordering | PASS |
| Drain-to-empty | PASS |
| Simultaneous read/write when empty | PASS |
| Simultaneous read/write at partial occupancy | PASS |
| Pointer wrap-around during directed tests | PASS |

## Simulation Results

- Simulator: Icarus Verilog
- Simulation Platform: EDA Playground
- Waveform Viewer: EPWave
- Testbench Status: PASS
- Reported Errors: 0
- Simulation Duration: 370 ns

```text
VCD info: dumpfile fifo_wave.vcd opened for output.
PASS: all synchronous FIFO directed tests passed
```

### Simulation Output

![Simulation Output](Log%20Output.png)

### Simulation Waveform

![FIFO Waveform](waveform.png)

## Repository Structure

```text
asynchronous-fifo-cdc/
├── sync_fifo.v
├── tb_sync_fifo.v
├── waveform.png
├── Log Output.png
└── README.md
```

## How to Run

### Using Icarus Verilog

```bash
iverilog -g2012 -o fifo_sim sync_fifo.v tb_sync_fifo.v
vvp fifo_sim
```

### View Waveform Using GTKWave

```bash
gtkwave fifo_wave.vcd
```

### Using EDA Playground

1. Open https://www.edaplayground.com/
2. Paste the RTL code into the Design pane.
3. Paste the testbench into the Testbench pane.
4. Select Icarus Verilog.
5. Enable Open EPWave after run.
6. Run the simulation and analyze the waveforms.

## Tools and Technologies

- Verilog HDL
- Icarus Verilog
- EDA Playground
- EPWave
- GTKWave
- Git and GitHub

## What I Learned

- Digital memory architecture
- Parameterized RTL design
- Circular buffer implementation
- Read and write pointer management
- Extra pointer bit technique
- Full and empty detection
- Simultaneous read/write handling
- Self-checking testbench development
- Waveform analysis and debugging
- Technical project documentation

## Future Improvements

- Randomized verification with an independent scoreboard
- Additional FIFO depth and width configurations
- Two-flop synchronizers
- Binary-to-Gray code conversion
- Dual-clock Asynchronous FIFO
- CDC verification and RTL synthesis

## Current Project Status

Week 01 Synchronous FIFO design and directed functional verification
are completed.

Clock Domain Crossing and dual-clock FIFO implementation will be
developed in the upcoming milestones.

## Author

**Rajan Sharma**

B.Tech Electronics and Communication Engineering (ECE)

VLSI | RTL Design | Digital Electronics

Altrion Winter Cohort 01

- [GitHub](https://github.com/rajanvns630)
- [LinkedIn](https://www.linkedin.com/in/rajan-sharma-592055209/)

---

This repository documents my practical learning journey in VLSI
RTL Design and Functional Verification.
