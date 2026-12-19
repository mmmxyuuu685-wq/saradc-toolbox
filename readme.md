# SAR ADC Toolbox

A MATLAB model of an ideal, single-ended successive approximation register (SAR) ADC. A conventional binary-weighted (CBW) capacitor DAC samples the input on its bottom plates and resolves one bit per comparison.

[Quick start](#quick-start) · [Code structure](#code-structure) · [Configuration](#configuration) · [One conversion](#one-conversion) · [Transient](#transient) · [Dynamic](#dynamic) · [Static](#static) · [CDAC power](#cdac-power)

| Default ADC | Input range | Sample rate | Unit capacitor | LSB |
| --- | --- | --- | --- | --- |
| 10 bits | 0–1 V | 10 MS/s | 10 fF | 0.9765625 mV |

## Quick start

Open the folder containing this README as the MATLAB current folder. The project was tested with MATLAB R2024b.

```matlab
addpath( 'sim-config', 'models', 'function', 'testbench' )
generateFigures()
```

[generateFigures.m](testbench/generateFigures.m) runs all six transient combinations and the three other tests. It writes **11 simulation PNGs at 300 DPI** to [drawing/](drawing/). Running it again replaces the simulation plots with the same names. The architecture and circuit drawings stay in place.

To inspect numerical results, run any testbench independently after `addpath`. Each call updates its own plots and returns a MATLAB structure.

| Run | Inspect first | What it tells you |
| --- | --- | --- |
| [`t = simulateTransientTest();`](testbench/simulateTransientTest.m) | `t.vIn`, `t.code`, `t.vRec`, `t.vTop` | How one input record is quantized and how one sample is resolved |
| [`d = simulateDynamicTest();`](testbench/simulateDynamicTest.m) | `d.inputFrequency`, `d.sndr`, `d.sfdr`, `d.enob` | Where the tone falls and how much power remains outside it |
| [`s = simulateStaticTest();`](testbench/simulateStaticTest.m) | `s.ramp.transition`, `s.histogram.dnl`, `s.histogram.inl` | Where the code changes and how accurately the code widths match one LSB |
| [`c = simulateCdacPower();`](testbench/simulateCdacPower.m) | `c.bitEnergy`, `c.energy`, `c.meanEnergy`, `c.power` | What the reference sources supply per bit, per conversion and per second |

## Code structure

The green blocks supply parameters, the blue blocks build and run the ADC, and the yellow blocks process its outputs. Each testbench selects the blocks it needs. For example, the dynamic test sends raw codes directly to the FFT, while the ramp test also needs the reconstructed voltage.

[![SAR ADC architecture showing the four configuration blocks, three model wrappers and four processing paths](drawing/saradc-toolbox.png)](drawing/saradc-toolbox.png)

[Architecture source for diagrams.net](drawing/saradc-toolbox.drawio)

| Folder | Responsibility |
| --- | --- |
| [sim-config/](sim-config/) | Four functions define the simulation parameters. Change test conditions here. |
| [testbench/](testbench/) | Four independent testbenches assemble the parameter structure, choose the stimulus, run conversions and collect measurements. A fifth function regenerates all figures. |
| [models/](models/) | Three wrappers coordinate stimulus generation, CDAC construction and the SAR bit loop. |
| [function/](function/) | Single-purpose functions implement waveform generation, circuit equations, decisions, measurements and plotting. Each file defines one function with the same name. |
| [drawing/](drawing/) | Architecture, sampling schematic and simulation plots. |
| [literature/](literature/measurements.md) | Measurement equations, assumptions and references in Chinese. |
| [coding-style/](coding-style/coding-sytle.md) | MATLAB naming, formatting and plotting conventions. |

### Follow a sample through the code

The call tree below shows the main functions used for one transient record. The testbench builds the array once, then reuses it for every block.

```text
simulateTransientTest
├── configSimulationTypes, configPowerSupply, configSimulationPrecision, configCdacTopology
├── generateCDAC
│   └── synthesizeCDAC
├── For each acquisition block
│   ├── generateStimuli
│   │   └── generateDC, generateSine or generateRamp
│   ├── abstractSarADC
│   │   └── For each bit, from MSB to LSB
│   │       ├── computeCDAC
│   │       ├── compareVoltage
│   │       └── updateSAR
│   └── reconstructVoltage
├── plotTransient
└── plotTopPlateWaveform for the selected record
```

1. The testbench builds `p` from the four configuration functions. It describes the input record in `block`, including the sample times in seconds.
2. [generateStimuli](models/generateStimuli.m) selects [generateDC](function/generateDC.m), [generateSine](function/generateSine.m) or [generateRamp](function/generateRamp.m) and returns the column vector `stimulus.vIn`. The transient, FFT and histogram tests share the same sine generator. Each testbench sets its own frequency and peak amplitude.
3. [generateCDAC](models/generateCDAC.m) calls [synthesizeCDAC](function/synthesizeCDAC.m) once per testbench run. It returns the capacitances, their sum and their fractions of the total in `CDAC.cap`, `CDAC.totalCap` and `CDAC.ratio`.
4. [abstractSarADC](models/abstractSarADC.m) processes all samples in a block together. For each bit, [computeCDAC](function/computeCDAC.m) evaluates the trial voltage, [compareVoltage](function/compareVoltage.m) makes the decision, and [updateSAR](function/updateSAR.m) updates the code and the retained capacitance ratio.
5. The testbench passes the required fields to the measurement functions. The plotters share [createFigure](function/createFigure.m) for styling and [exportFigure](function/exportFigure.m) for PNG export.

For a block of **M samples** and **N bits**, `sarADC.code` is M × 1 and `sarADC.decision` is M × N, ordered from MSB to LSB. When a trace is requested, `sarADC.vTop` is a 1 × (N + 2) row for the selected sample. Other blocks return an empty trace.

## Configuration

Edit the relevant file, save it and rerun the testbench. The same settings apply when you run `generateFigures()`.

| File | Structure | Default values |
| --- | --- | --- |
| [configCdacTopology.m](sim-config/configCdacTopology.m) | `p.topology` | `adcResolution = 10`, `unitCap = 10e-15` F |
| [configPowerSupply.m](sim-config/configPowerSupply.m) | `p.supply` | `vRefN = 0` V, `vRefP = 1` V |
| [configSimulationPrecision.m](sim-config/configSimulationPrecision.m) | `p.precision` | `fs = 10e6` Hz, `blockLen = 128`, `numBlocks = 3`, `traceSample = 8`, `fftLen = 16384`, `stepLSB = 0.01`, `histLen = 2^20` |
| [configSimulationTypes.m](sim-config/configSimulationTypes.m) | `p.types` | `mode = "Burst"`, `waveform = "Sine"`, `dcLevel = 0.68` V, `inputFrequency = 156.25e3` Hz, `inputAmplitude = 0.45` V, `toneBin = 103`, `levelDBFS = -1`, `cycles = 17`, `overdrive = 0.01` |

**To inspect a later block**, set `mode = "Continuous"` and `traceSample = 136` in the corresponding configuration files. With 128 samples per block, this selects sample 8 of block 2. Keep the index within the selected record. Burst captures one block.

**To change the FFT tone**, edit `toneBin`. The transient sine uses `inputFrequency` in Hz. The histogram sine uses `cycles` over the entire histogram record.

## One conversion

The schematic uses four bits so each capacitor and switch is visible. The default simulations below use ten bits.

[![Four-bit CBW circuit in the sampling phase, with the top plate grounded and all bottom plates connected to the input](drawing/ideal-cbw.png)](drawing/ideal-cbw.svg)

[Open the vector schematic](drawing/ideal-cbw.svg)

The array runs from the MSB capacitor down to the LSB capacitor, followed by the dummy capacitor C₀. A four-bit array has weights `[8, 4, 2, 1, 1]` and a total capacitance of 16 unit capacitors.

1. **Sample** the input with the top plate grounded and every bottom plate connected to the input.
2. **Hold** the charge by opening the top-plate switch and moving every bottom plate to the low reference. The top-plate voltage becomes `vRefN - vIn`.
3. **Convert** from MSB to LSB. Trial-connect the current capacitor to the high reference. Keep the bit when the top-plate voltage is at or below 0 V. The dummy capacitor stays at the low reference throughout conversion.

### Four-bit hand check

Run this example after adding the project folders to the MATLAB path. It changes only the local structure `p` and leaves the configuration files and plots untouched.

```matlab
p.supply = configPowerSupply();
p.topology = configCdacTopology();
p.topology.adcResolution = 4;
p.supply.vRefN = 0;
p.supply.vRefP = 1;

stimulus.vIn = 0.68;
stimulus.traceIndex = 1;
CDAC = generateCDAC( p.topology );
sarADC = abstractSarADC( p, stimulus, CDAC );
vRec = reconstructVoltage( p, sarADC );

assert( isequal( sarADC.decision, [ 1, 0, 1, 0 ] ) )
assert( sarADC.code == 10 && vRec == 0.625 )
```

| Stage | Trial code | Top plate | Decision |
| --- | --- | ---: | --- |
| Sample | — | 0 V | — |
| Hold | — | −0.6800 V | — |
| C₄ (MSB) | 1000 | −0.1800 V | Keep |
| C₃ | 1100 | +0.0700 V | Clear |
| C₂ | 1010 | −0.0550 V | Keep |
| C₁ (LSB) | 1011 | +0.0075 V | Clear |

The last trial is positive, so the LSB clears. The final code is **1010₂ = 10**, and the ideal DAC reconstructs **0.625 V**.

## Transient

[simulateTransientTest](testbench/simulateTransientTest.m) captures a record, converts it in blocks and calls [reconstructVoltage](function/reconstructVoltage.m). Each [transient plot](function/plotTransient.m) shows the sampled input, the ADC output code and the reconstructed voltage on a common time axis.

### Top-plate waveform

[plotTopPlateWaveform](function/plotTopPlateWaveform.m) shows a single conversion. The configured burst sine selects sample 8, where the input is 0.785477 V and the output is code 804. Steps 1 and 2 are sample and hold. Steps 3 through 12 show the trial voltage immediately before each comparison.

![Ten-bit top-plate trace for sample 8 of the burst sine, showing sampling, hold and ten bit trials](drawing/top-plate-waveform.png)

The dashed line marks the grounded comparator input. Equal step widths represent conversion order. The model does not simulate analog settling time.

### Burst and continuous records

Burst captures **128 samples**. Continuous captures **three consecutive blocks**, or **384 samples**. The time index keeps increasing across block boundaries. Select either image in a row to view the full-resolution PNG.

| Burst | Continuous |
| --- | --- |
| **DC** · A 0.68 V input gives code 696. | **DC** · Code 696 stays constant across all three blocks. |
| [![Burst DC input, output code and reconstruction](drawing/transient-burst-dc.png)](drawing/transient-burst-dc.png) | [![Continuous DC input, output code and reconstruction](drawing/transient-continuous-dc.png)](drawing/transient-continuous-dc.png) |
| **Sine** · Two cycles at 156.25 kHz | **Sine** · Six cycles with continuous phase across blocks |
| [![Burst sine input over two periods and its quantized output](drawing/transient-burst-sine.png)](drawing/transient-burst-sine.png) | [![Continuous sine input over six periods and its quantized output](drawing/transient-continuous-sine.png)](drawing/transient-continuous-sine.png) |
| **Ramp** · One full sweep across 128 samples | **Ramp** · One full sweep across all 384 samples |
| [![Burst ramp sweeping the input range once](drawing/transient-burst-ramp.png)](drawing/transient-burst-ramp.png) | [![Continuous ramp spanning all three blocks](drawing/transient-continuous-ramp.png)](drawing/transient-continuous-ramp.png) |

## Dynamic

[simulateDynamicTest](testbench/simulateDynamicTest.m) generates a coherent sine and passes the raw ADC codes to [computeSNDR](function/computeSNDR.m). The input completes exactly `toneBin` cycles over `fftLen` samples. Choose a power of two for `fftLen` and a positive odd `toneBin` below `fftLen / 2`. This keeps the tone bin and record length coprime.

```text
Input frequency = toneBin × fs / fftLen
                = 103 × 10,000,000 / 16,384
                = 62,866.2109375 Hz
```

![Single-sided FFT with the fundamental near 0.063 MHz, ENOB of 10.00 bits and SFDR of 82.03 dBc](drawing/dynamic-psd.png)

[plotDynamicPSD](function/plotDynamicPSD.m) shows the **power in each FFT bin** in dBFS. The FFT uses mean-removed codes without a window. The low-level components come from quantization in this ideal model. The model includes no analog noise source.

MATLAB indices start at 1. The DC component occupies `d.powerDBFS( 1 )`, so the default tone at bin 103 is stored in `d.powerDBFS( 104 )`.

| Result | Default value | Interpretation |
| --- | ---: | --- |
| `d.inputFrequency` | 62.8662 kHz | Actual tone frequency, stored in Hz |
| `d.sndr` | 60.9532 dB | Fundamental power relative to all remaining non-DC power, including harmonics |
| `d.sfdr` | 82.0332 dBc | Fundamental power relative to the largest spur |
| `d.enob` | 9.9989 bits | Effective resolution with the −1 dBFS input correction |

## Static

[simulateStaticTest](testbench/simulateStaticTest.m) runs two measurements through [computeLinearity](function/computeLinearity.m). Both return DNL and endpoint INL. The two plots use different measurements.

### Transfer function from the ramp

The back-to-back test sweeps the input in 0.01 LSB steps and reconstructs each output code with an ideal DAC. A downward jump in `s.ramp.error` locates a transition between two samples. The midpoint estimates the threshold.

![Single-ended transfer characteristic from 0 to 1 V with the ADC staircase and a dashed linear reference](drawing/transfer-function.png)

[plotTransferFunction](function/plotTransferFunction.m) draws the measured staircase in blue and a continuous reference in black. At 10 bits the staircase has **1,024 levels** and **1,023 transitions**. The first transition is at 0.9765625 mV. At 1 V the continuous reference reaches 1,024, while the largest valid ADC code is 1,023.

### DNL and INL from the sine histogram

The second test captures 17 cycles in 1,048,576 samples. The sine amplitude exceeds half the reference span by 1%, so the waveform crosses every internal transition. Each interior code count is compared with its expected count under a sine input.

![Sine histogram DNL and endpoint INL on matching axes from minus one to plus one LSB](drawing/static-linearity.png)

[plotLinearity](function/plotLinearity.m) uses the same ±1 LSB scale on both panels. DNL measures the width error of each interior code. INL accumulates these errors and removes the line through the endpoints. Finite histogram counts explain the small deviations around zero.

| Measurement | Maximum absolute DNL | Maximum absolute INL |
| --- | ---: | ---: |
| `s.ramp` | 0 LSB | 0 LSB |
| `s.histogram` | 0.002988 LSB | 0.001549 LSB |

## CDAC power

[simulateCdacPower](testbench/simulateCdacPower.m) applies a ramp with one sample at the center of each ideal code interval. [computeCdacPower](function/computeCdacPower.m) reconstructs the switch states from the SAR decisions and sums the work done by the reference sources during all bit trials.

![CDAC switching energy per conversion versus output code, with the mean energy and reference power](drawing/cdac-power.png)

[plotCdacPower](function/plotCdacPower.m) displays energy per conversion in pJ. For the 1,024 equally weighted output codes, the mean is **6.8167 pJ**. Multiplying by 10 MS/s gives **68.1667 µW**. MATLAB returns `c.energy` and `c.meanEnergy` in joules and `c.power` in watts.

The estimate covers the CDAC reference sources through the last comparison. It excludes reset, the next sampling event, the input driver, the comparator and digital logic. The model assumes ideal capacitors and switches with no mismatch or parasitics.

[Measurement equations and sources](literature/measurements.md) · [Back to top](#sar-adc-toolbox)
