# Digital-Filter-Desgin-Verilog-Project
Designed and simulated a Digital FIR filter using Verilog HDL. Implemented multi-tap architecture with shift registers, multipliers, and adders. Verified functionality in Vivado and analyzed latency, throughput, and hardware efficiency.

# FIR Filter (Verilog RTL)

A synthesizable 4-tap Finite Impulse Response (FIR) filter (`fir_filter`) written in Verilog, implemented as a direct-form structure with a tapped delay line. Includes a testbench that drives a ramp input sequence and a simulation waveform confirming correct convolution behavior.

## Features

- 4-tap direct-form FIR filter
- Signed 8-bit input, signed 16-bit output (headroom for coefficient gain and accumulation)
- Fully synchronous, single clock domain
- Synchronous active-high reset that clears the delay line and output
- Fixed integer coefficients, easily reconfigurable via parameters

## Filter Equation

The filter implements a standard 4-tap FIR convolution:

```
y[n] = b0*x[n] + b1*x[n-1] + b2*x[n-2] + b3*x[n-3]
```

## Coefficients

| Coefficient | Value |
|-------------|-------|
| `b0`        | 1     |
| `b1`        | 2     |
| `b2`        | 2     |
| `b3`        | 1     |

This gives the filter a symmetric `[1, 2, 2, 1]` impulse response (a simple low-pass / smoothing filter). Coefficients are declared as Verilog `parameter`s and can be overridden at instantiation or edited directly for a different frequency response.

## Module Interface

```verilog
module fir_filter(
    input                     clk,
    input                     rst,
    input  signed [7:0]       x_in,
    output reg signed [15:0]  y_out
);
```

| Port    | Direction | Width       | Description                          |
|---------|-----------|-------------|----------------------------------------|
| `clk`   | input     | 1           | System clock                           |
| `rst`   | input     | 1           | Synchronous, active-high reset         |
| `x_in`  | input     | 8 (signed)  | Current input sample                   |
| `y_out` | output    | 16 (signed) | Filtered output sample, registered     |

## Internal Structure

- `x1`, `x2`, `x3` — 8-bit signed shift registers forming the 3-sample delay line
- On every rising clock edge (when not in reset):
  1. The delay line shifts: `x3 ← x2`, `x2 ← x1`, `x1 ← x_in`
  2. `y_out` is updated with the weighted sum of the current sample and the three delayed samples (using the pre-shift values, i.e. the delay line as it stood *before* this clock edge)
- On `rst`, the delay line and `y_out` are synchronously cleared to zero

Because `y_out` is registered, there is a one-clock-cycle pipeline latency between `x_in` and the corresponding term entering `y_out`.

## Project Structure

```
fir-filter-project/
├── fir_filter.v          # FIR filter RTL module
├── fir_filter_tb.v       # Testbench (ramp input stimulus)
└── README.md
```

## Simulation

The testbench (`fir_tb`) instantiates `fir_filter` as `uut`, generates a 10 ns half-period clock (100 MHz), and applies a short input ramp after releasing reset:

```verilog
rst = 1; x_in = 0;
#20 rst = 0;

#10 x_in = 1;
#10 x_in = 2;
#10 x_in = 3;
#10 x_in = 4;
#10 x_in = 5;
#10 x_in = 0;

#100 $finish;
```

### Running the Simulation

Using Icarus Verilog and GTKWave (or an equivalent simulator such as Vivado/ModelSim):

```bash
iverilog -o FIR fir_filter.v fir_filter_tb.v
vvp FIR
gtkwave dump.vcd
```

### Waveform Verification

The simulation waveform confirms the FIR convolution is computed correctly as `x_in` steps through `1, 2, 3, 4, 5`. For example, `y_out` evaluates to `0x0001, 0x0004, 0x0009, 0x000F, 0x0015` on successive clocks — consistent with `y[n] = x_in + 2·x1 + 2·x2 + x3` using the delay-line values present at each edge, with reset correctly holding `y_out` at `0x0000` beforehand.

## Notes / Possible Extensions

- Coefficients are unscaled integers; for real DSP use, they would typically be fixed-point (Q-format) fractional values with an output right-shift/rounding stage
- No input/output valid or ready handshaking — the filter is free-running and updates every clock
- Could be extended with:
  - Parameterizable tap count (`N`-tap FIR via generate blocks)
  - Fixed-point coefficient scaling with rounding/saturation
  - Enable/valid signaling for use in a streaming datapath

## License

This project is licensed under the MIT License.
