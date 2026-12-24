# RISC-V-Pipeline-Core

## Overview

A 32-bit RISC-V processor implemented in Verilog HDL using a five-stage
pipelined architecture based on the RV32I instruction set.

The processor divides instruction execution into five stages:

1.  **Instruction Fetch (IF):** Fetches the instruction from instruction
    memory using the Program Counter (PC). The PC is normally updated by
    4.
2.  **Instruction Decode (ID):** Decodes the instruction, reads source
    registers from the register file, and generates control signals.
3.  **Execute (EX):** Performs ALU operations, evaluates branch
    conditions, and calculates load/store memory addresses.
4.  **Memory Access (MEM):** Reads from or writes to data memory when
    required.
5.  **Write Back (WB):** Writes the final ALU result or memory data into
    the destination register.

Pipeline registers separate the five stages, allowing multiple
instructions to be processed simultaneously.

## Processor Components

-   Program Counter (PC)
-   Instruction Memory
-   Register File
-   Control Unit
-   Instruction Decoder
-   ALU
-   Data Memory
-   Pipeline Registers
-   Hazard Unit
-   Forwarding Unit

The processor uses 32 general-purpose registers (`x0`--`x31`), each 32
bits wide. Register `x0` is hardwired to zero.

## Pipeline Hazards

The processor handles data hazards using **data forwarding
(bypassing)**.

The Hazard Unit compares the source registers of the instruction in the
Execute stage (`Rs1E`, `Rs2E`) with the destination registers of
instructions in the Memory stage (`RdM`) and Writeback stage (`RdW`).

Forwarding selections:

  Selection   Source
  ----------- -------------------------------------------------------
  `00`        Register values from the ID/EX pipeline register
  `10`        EX/MEM pipeline register (Memory-stage forwarding)
  `01`        MEM/WB pipeline register (Writeback-stage forwarding)

The Memory-stage forwarding check has priority over the Writeback-stage
check because it contains the more recent result.

## Test Program

The following instructions are used to observe instruction execution and
data forwarding through the pipeline:

  -------------------------------------------------------------------------------
  Memory                       PC Hex           Instruction         Expected
                                                                    result
  ------------- ----------------- ------------- ------------------- -------------
  `mem[0]`                 `0x00` `00500293`    `addi x5, x0, 5`    `x5 = 5`

  `mem[1]`                 `0x04` `00300313`    `addi x6, x0, 3`    `x6 = 3`

  `mem[2]`                 `0x08` `006283B3`    `add x7, x5, x6`    `x7 = 8`

  `mem[3]`                 `0x0C` `00002403`    `lw x8, 0(x0)`      `x8` receives
                                                                    data from
                                                                    memory
                                                                    address `0`

  `mem[4]`                 `0x10` `00100493`    `addi x9, x0, 1`    `x9 = 1`

  `mem[5]`                 `0x14` `00940533`    `add x10, x8, x9`   `x10 = 1`
                                                                    when memory
                                                                    address `0`
                                                                    contains `0`
  -------------------------------------------------------------------------------

## Expected Register Values

  Register     Value
  ---------- -------
  `x5`             5
  `x6`             3
  `x7`             8
  `x8`             0
  `x9`             1
  `x10`            1
