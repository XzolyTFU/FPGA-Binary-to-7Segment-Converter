# FPGA — Binary-to-Seven-Segment Converter (VHDL)

A digital-design lab project for the *Programmierbare Logik* course at
**Berliner Hochschule für Technik (BHT)**. An 8-bit binary number is
converted into a decimal value and shown on the seven-segment displays of
an Intel/Altera **DE2-115** FPGA board.

The design is built in three stages:

1. **BCD-to-Seven-Segment converter** — a purely combinational VHDL module
   that maps a 4-bit BCD digit to the seven segments `a`–`g` (active-low),
   with lamp-test and blanking inputs.
2. **Shift-Add-3 IP core (analysis)** — a clock-synchronous binary-to-BCD
   converter based on the double-dabble (Shift-Add-3) algorithm, with a
   three-state FSM (`IDLE`, `SHIFT`, `ADD_3`). Verified with a
   self-checking testbench.
3. **Structural top level** — both modules wired together so a binary
   value from the board switches is converted to BCD and displayed as a
   decimal number across three seven-segment digits.

## Tools

- VHDL (IEEE `std_logic_1164`, `numeric_std`)
- ModelSim — functional simulation
- Intel Quartus Prime — synthesis, RTL viewer, state-machine viewer
- Terasic DE2-115 FPGA board (Cyclone IV)

## Repository structure

```
src/   bcd_to_7seg.vhd             combinational BCD-to-7-segment converter
       binary_to_7seg_top.vhd      structural top level for the DE2-115
tb/    bcd_to_7seg_tb.vhd          testbench for the converter
       tb_binary_to_bcd.vhd        self-checking testbench for the IP core
       tb_binary_to_7seg_core.vhd  testbench for the full conversion chain
docs/  Laborbericht_FPGA.pdf       full lab report (simulations, RTL, board test)
```

## Notes

This was a **team lab project** (4 students). The repository contains the
VHDL written by the team; the report in `docs/` documents the simulations,
RTL/FSM viewers and the test on real hardware.

**My contribution (Louai Ben Ahmed):** VHDL design and coding, plus
bring-up and testing of the design on the DE2-115 FPGA board.

Before a full compile, note that two referenced files are **not included**
because they were lab-provided / kept in the local project folder:

- `shift_add3` / `binary_to_bcd` — the Shift-Add-3 IP core
- `binary_to_7seg_core` — wrapper used by `tb_binary_to_7seg_core`

Also, `binary_to_7seg_top.vhd` instantiates `bcd_to_7seg` with the port
names `bcd` / `seg`, while the entity in `src/` uses `bcd_in` / `segments`.
These should be aligned before synthesis. (Kept verbatim from the report.)

Academic project — shared for portfolio purposes.
