# Basys 3 Stopwatch

A digital stopwatch designed in SystemVerilog and running on a Digilent Basys 3 (AMD Artix-7) FPGA. It counts in hundredths of a second on the 4-digit 7-segment display, with debounced start/stop and reset buttons, and is verified with self-checking testbenches.

<!-- Add your demo GIF here once recorded: -->
<!-- ![Demo](docs/demo.gif) -->

## Features

- Displays time as `SS.hh` (00.00 to 59.99), then wraps to 00.00
- Start/stop toggle and reset buttons
- Button debouncing with a two-flip-flop synchronizer and edge detection
- Fully synchronous design: one 100 MHz clock, with a 100 Hz enable pulse instead of a derived clock
- Self-checking testbenches for the counter, debouncer and control state machine

## Controls

| Button | Action |
|---|---|
| BTNC (center) | Start / stop |
| BTNU (up) | Reset to 00.00 |

## Architecture

```mermaid
flowchart LR
    CLK[100 MHz clock] --> TICK[tick_gen<br/>100 Hz pulse]
    BTNC[BTNC] --> DB1[debounce] -->|press| FSM[stopwatch_fsm<br/>STOPPED / RUNNING]
    BTNU[BTNU] --> DB2[debounce] -->|reset| FSM
    TICK --> EN((AND))
    FSM -->|running| EN
    EN -->|enable| CNT[time_counter<br/>BCD digits SS.hh]
    CNT --> DISP[display mux<br/>+ hex_to_7seg]
    DISP --> SEG[7-segment display]
```

| Module | Description |
|---|---|
| `top` | Connects all modules and multiplexes the four display digits |
| `tick_gen` | Divides the 100 MHz clock into a one-cycle pulse every 10 ms (parameterized) |
| `time_counter` | Four chained BCD counters (0-9, 0-9, 0-9, 0-5) with carry |
| `debounce` | Synchronizer, debounce timer (10 ms) and rising-edge detector |
| `stopwatch_fsm` | Two-state FSM that toggles between STOPPED and RUNNING |
| `hex_to_7seg` | Converts a 4-bit value into an active-low segment pattern |

**Display multiplexing:** all four digits share the same segment lines, so the design lights one digit at a time, switching every ~2.6 ms (about 95 full refreshes per second), which looks continuous to the eye.

## Verification

Both testbenches compare the design against a reference model and print PASS or FAIL.

| Testbench | What it checks | Result |
|---|---|---|
| `tb_time_counter` | Every value from 00.00 to 59.99 plus the wrap to 00.00 (6,000+ checks), holding while disabled, and reset mid-count | PASS |
| `tb_buttons` | Randomized contact bounce on press and release produces exactly one press; start, stop, long hold, reset, and short glitches being ignored | PASS |

Timing parameters (`DIVIDE`, `STABLE_CYCLES`) are reduced in simulation so tests run in microseconds instead of seconds.

## Results

<!-- TODO: fill in from Vivado (Open Implemented Design > Report Utilization / Report Timing Summary) -->

| Metric | Value |
|---|---|
| Target device | Artix-7 XC7A35T (Basys 3) |
| Clock | 100 MHz |
| LUTs | TODO |
| Flip-flops | TODO |
| Timing (WNS) | TODO |

## Build

Requires AMD Vivado (the free edition supports this board).

1. Clone this repo.
2. In Vivado, open the Tcl Console and run:
   ```
   source <path-to-repo>/scripts/build.tcl
   ```
   This creates the project in `build/`, then synthesizes, implements and generates the bitstream.
3. Open the Hardware Manager and program the board with `build/stopwatch/stopwatch.runs/impl_1/top.bit`.

To run the testbenches, open the generated project and use **Run Simulation > Run Behavioral Simulation** with the testbench set as the simulation top.

## Repository structure

```
rtl/           design source files
tb/            testbenches
constraints/   pin and clock constraints for the Basys 3
scripts/       build script to recreate the Vivado project
docs/          images and demo
```
