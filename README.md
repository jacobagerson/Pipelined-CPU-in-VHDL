Course: EE-25 Computer Organization
Author: Jacob Gerson

This project implements a pipelined LEGv8 processor with support for data hazard resolution through forwarding and stalling (hazard detection). It builds on previous labs by addressing the limitations of a basic pipelined design that lacks hazard mitigation.

The processor was designed, simulated, and verified using VHDL testbenches and waveform analysis.

Features

5-stage pipelined CPU (IF, ID, EX, MEM, WB), Forwarding Unit, EX-stage forwarding, MEM-stage forwarding (load-use cases), Hazard Detection Unit

The processor supports the following LEGv8 instructions:

ADD, ADDI, AND, ANDI, B, CBZ, CBNZ, LDUR, STUR, LSL, LSR, ORR, ORRI, SUB, SUBI, NOP

pipelinedcpu1.vhd – Main processor implementation

This project demonstrates a functional pipelined LEGv8 CPU with effective data hazard handling using forwarding and stalling. The lab reinforces key concepts in modern processor design, including pipeline performance tradeoffs and hazard management.
