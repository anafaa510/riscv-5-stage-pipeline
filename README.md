# 5-stage pipelined RISC-V processor

A 32-bit pipeline (IF, ID, EX, MEM, WB) written in Verilog.

Instructions: add, sub, and, or, slt, addi, lw, sw, beq, jal

Hazard handling: data forwarding, load-use stall, branch and jump flush.

Top module: cpu_flush.v
Tests: cpu_flush_tb.v, cpu_stall_tb.v, cpu_ops_tb.v
Simulator: Icarus Verilog 12.0
