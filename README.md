Lab 5 – Pipelined LEGv8 Processor with Hazard Handling

Course: EE-25 Computer Organization
Author: Jacob Gerson
Date: December 2025

Overview

This project implements a pipelined LEGv8 processor with support for data hazard resolution through forwarding and stalling (hazard detection). It builds on previous labs by addressing the limitations of a basic pipelined design that lacks hazard mitigation.

The processor was designed, simulated, and verified using VHDL testbenches and waveform analysis.

Features

5-stage pipelined CPU (IF, ID, EX, MEM, WB)

Forwarding Unit

EX-stage forwarding

MEM-stage forwarding (load-use cases)

Hazard Detection Unit

Detects load-use hazards

Inserts pipeline bubbles (NOPs) when required

Correct execution of arithmetic, memory, and branch instructions

Supported Instruction Subset

The processor supports the following LEGv8 instructions:

ADD, ADDI, AND, ANDI
B, CBZ, CBNZ
LDUR, STUR
LSL, LSR
ORR, ORRI
SUB, SUBI
NOP

Design Summary
Forwarding

Resolves data hazards by dynamically selecting ALU operands

Handles dependencies between sequential R-type instructions

Supports forwarding from both EX and MEM stages

Stalling (Hazard Detection)

Detects load-use hazards

Inserts a NOP to delay dependent instructions

Prevents incorrect execution due to unavailable load data

Verification

A single testbench with a 10 ns clock period was used

Two assembly programs (p1.asm and p2.asm) validated:

Arithmetic and memory dependencies

Forwarding correctness

Load-use hazard stalling

Control hazards (branch behavior)

Waveforms confirm correct forwarding and stalling behavior.
Note: STUR forwarding was not implemented, so store instructions may write stale data.

Known Limitations

No control hazard mitigation (branches resolve late)

No forwarding support for STUR instructions

Files

pipelinedcpu1.vhd – Main processor implementation

Testbenches and instruction memories for simulation

Waveforms generated using GTKWave

Conclusion

This project demonstrates a functional pipelined LEGv8 CPU with effective data hazard handling using forwarding and stalling. The lab reinforces key concepts in modern processor design, including pipeline performance tradeoffs and hazard management.
