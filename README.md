
# 16-bit Processor Design using Verilog HDL

A custom 16-bit processor designed and implemented using Verilog HDL, featuring an integrated datapath, control unit, arithmetic logic unit, register file, and memory modules.

## Project Overview

This project focuses on the RTL design and functional verification of a custom 16-bit processor. Individual hardware modules were developed and integrated into a complete processor architecture capable of executing arithmetic, logical, memory, and control-flow instructions.

## Architecture

The processor consists of the following modules:

- **Program Counter (PC):** Maintains the address of the current instruction and supports sequential execution, branching, and jumps.
- **Instruction Memory:** Stores the program instructions.
- **Control Unit:** Decodes instructions and generates the corresponding control signals.
- **Register File:** Contains eight 16-bit general-purpose registers.
- **ALU:** Performs arithmetic and logical operations.
- **Data Memory:** Supports memory read and write operations.
- **Writeback Logic:** Selects the appropriate result to be written back into the register file.

## Instruction Set

The processor supports the following instructions:

| Category | Instructions |
|---|---|
| Arithmetic | ADD, SUB, ADDI |
| Logical | AND, OR, XOR, NOT |
| Data Transfer | LDI, LD, ST, MOV |
| Control Flow | BEQ, BNE, JMP |
| Processor Control | HALT |

## Technical Specifications

- Data width: 16 bits
- General-purpose registers: 8
- Register width: 16 bits
- Instruction width: 16 bits
- Instruction memory: 16 words
- Data memory: 16 words
- HDL: Verilog / SystemVerilog-compatible RTL

## Verification and Simulation

The processor was simulated using **Icarus Verilog on EDA Playground**.
### 

![Simulationblock]([screenshots/simulation_output.png](https://github.com/arundhutipaladhi2020-jpg/16-bit-Processor-Verilog/blob/main/Screenshot%202026-12-01%20203851.png))

### Processor Simulation Output

![Simulation output]([screenshots/waveform.png](https://github.com/arundhutipaladhi2020-jpg/16-bit-Processor-Verilog/blob/main/Screenshot%202026-12-01%20204034.png))

Functional verification covered:

- Arithmetic and logical operations
- Immediate operations
- Register-to-register data transfer
- Memory read and write operations
- Conditional branching
- Unconditional jumps
- HALT functionality

**Result:** The implemented processor successfully passed the targeted functional simulation tests.

## Tools Used

- Verilog HDL
- EDA Playground
- Icarus Verilog

## Repository Structure

```text
16-bit-Processor-Verilog/
│
├── design.sv
├── testbench.sv
├── README.md
└── screenshots/
    ├── simulation_output.png
    └── waveform.png
```

## Future Improvements

- Five-stage pipelined architecture
- Data forwarding and hazard detection
- FPGA implementation using Xilinx Vivado

## Learning Outcomes

Through this project, I strengthened my understanding of:

- RTL design and hardware description
- Processor datapath and control architecture
- Instruction encoding and decoding
- Sequential and combinational logic
- Functional verification using simulation

---

**Designed and implemented as part of my learning journey in Digital Design and VLSI.**
