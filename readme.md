# SAR ADC Toolbox

This MATLAB project measures SNDR and ENOB for an ideal, single-ended SAR ADC. A conventional binary-weighted (CBW) capacitor array samples a full-scale sine wave on its bottom plates.

## Run the test

Open the folder containing this README in MATLAB. The test uses **Communications Toolbox** for [bit2int](https://www.mathworks.com/help/comm/ref/bit2int.html) and includes the two required Delta Sigma Toolbox functions. The project was tested with MATLAB R2024b.

The [testbench](testbench/simulateCbwSarAdcDynamicTest.m) starts with `clear`. Save any workspace variables you need before running it.

```matlab
run( 'testbench/simulateCbwSarAdcDynamicTest.m' )
```

The script prints `dynamicMetrics`, leaves the conversion results in the workspace and saves a 300 DPI spectrum in [drawing/](drawing/). The filename follows `p.window`. Rerunning the test updates only the selected window’s image.

## Change the test conditions

Edit [configCbwSarAdcDynamicTest.m](sim-config/configCbwSarAdcDynamicTest.m) and rerun the script. The configuration returns a single structure, `p`.

| Field | Default | Meaning |
| --- | ---: | --- |
| `adcResolution` | 10 | Bits per conversion |
| `fs` | 10 MS/s | Sampling rate in Hz |
| `unitCap` | 1 | Normalized unit capacitance |
| `vRef` | 1 V | Upper reference. The lower rail is ground. |
| `radix` | 2 | Binary weighting for the CBW array |
| `fftLen` | 256 | Samples per record. Use a power of two. |
| `randomFreqOn` | `false` | Set to `true` to draw a random odd prime bin. Use at least 8 samples in this mode. |
| `toneBin` | 63 | Input cycles per record in fixed mode |
| `window` | `'Hann'` | Select `'None'` or `'Hann'`. |

Choose a positive odd bin below `fftLen / 2` for fixed mode. The actual frequency is `samples.toneBin × fs / fftLen`. The default input completes 63 cycles at **2.4609375 MHz** and spans 0 to 1 V.

At 10 MS/s, the 256-point FFT has a bin spacing of 39.0625 kHz. With no window, the FFT processing gain for white noise is `10 log₁₀(fftLen / 2)`, or 21.07 dB here. Doubling the record length halves the bin spacing and lowers the average white noise power per bin by 3 dB. It also doubles the number of ADC conversions.

## How the code fits together

[![CBW SAR ADC dynamic test from configuration to the output spectrum](drawing/saradc-toolbox.png)](drawing/saradc-toolbox.drawio)

[Architecture source](drawing/saradc-toolbox.drawio) · [MATLAB coding style](coding-style/coding-style.md)

1. **Prepare the record.** [genSamples](function/genSamples.m) uses the fixed bin or calls [genToneBin](function/genToneBin.m) to select an odd prime using MATLAB's `primes`. [genSineWave](function/genSineWave.m) generates a full-scale sine wave. [genCbwCDAC](function/genCbwCDAC.m) builds the capacitor array once per record.
2. **Convert each sample.** [cbwSarADC](models/cbwSarADC.m) sets the trial bit, calls [computeCDAC](function/computeCDAC.m) for the top-plate voltage and keeps the bit if the voltage is zero or negative. The loop works from MSB to LSB and writes one row of decisions per sample.
3. **Analyze the record.** After the sample loop, `bit2int` converts all rows to unsigned codes in one call. [calculateAdcDynamicMetrics](function/calculateAdcDynamicMetrics.m) takes the FFT of those codes. [plotDynamicPerformance](function/plotDynamicPerformance.m) draws and exports the spectrum.

| Workspace variable | Default size | Contents |
| --- | --- | --- |
| `samples.data` | 256 × 1 | Input voltages in V |
| `capArray` | 1 × 11 | Ten bit capacitors followed by the dummy |
| `conversionResult` | 256 × 10 | One row per sample, MSB first |
| `adcCode` | 256 × 1 | Unsigned code values from 0 to 1023 |
| `dynamicMetrics.frequency` | 129 × 1 | Frequencies in Hz from DC through Nyquist |
| `dynamicMetrics.powerDBFS` | 129 × 1 | Power per bin in dBFS |

## One conversion

![Four-bit CBW SAR ADC sampling the input with the top plate grounded](drawing/ideal-cbw.png)

The four-bit array has weights `[8, 4, 2, 1, 1]`. All bottom plates sample the input. Once the top plate floats and the bottom plates switch to ground, the top-plate voltage becomes `−Vin`. The last unit is the dummy. It stays grounded during conversion and contributes to the total capacitance.

Each trial sets the current bit to 1, keeps the earlier decisions and sets the remaining bits to 0. The sampled charge is `qSample = −cTot × Vin`. The switched capacitors contribute `qDAC = Vref × dot(bitCaps, guess)`. Charge conservation gives `vTop = (qSample + qDAC) / cTot`. The dummy contributes to `cTot` and stays out of `qDAC`. The first transition occurs at one LSB.

With a 0.68 V input and a 1 V reference, the four trials give these decisions.

| Trial code | Top-plate voltage | Decision |
| --- | ---: | --- |
| `1000` | −0.1800 V | Keep the MSB |
| `1100` | +0.0700 V | Clear the second bit |
| `1010` | −0.0550 V | Keep the third bit |
| `1011` | +0.0075 V | Clear the LSB |

The final bits are **1010**. MATLAB reads bits down each column, so the script transposes the decision matrix before calling `bit2int` and transposes the result back to a column. The code for this sample is **10**.

## Read the spectrum

The figure title identifies the ADC and its nominal resolution. The labels show ENOB and SNDR. The lower limit of −120 dBFS sets the display range only.

![Hann-windowed output spectrum for a 10-bit SAR ADC at 10 MS/s](drawing/cbw-sar-adc-dynamic-psd-hann.png)

| Result | Default value | Interpretation |
| --- | ---: | --- |
| `dynamicMetrics.inputFrequency` | 2.4609375 MHz | Selected frequency, stored in Hz |
| `dynamicMetrics.sndr` | 62.18 dB | Fundamental relative to all other non-DC bins, including harmonics |
| `dynamicMetrics.enob` | 10.04 bits | Effective resolution from `(SNDR − 1.76) / 6.02` |

A short coherent record samples a finite set of input phases. Its quantization error can give an ENOB slightly above the nominal resolution.

## Select the FFT window

Set `p.window` in [configCbwSarAdcDynamicTest.m](sim-config/configCbwSarAdcDynamicTest.m) and rerun the test. Each option saves its own spectrum.

| `p.window` | Fundamental bins for tone 63 | Coherent gain | Equivalent noise bandwidth in bins |
| --- | --- | ---: | ---: |
| [`'None'`](drawing/cbw-sar-adc-dynamic-psd.png) | 63 | 1 | 1 |
| [`'Hann'`](drawing/cbw-sar-adc-dynamic-psd-hann.png) | 62 to 64 | 1/2 | 3/2 |

[windowingHann](function/windowingHann.m) subtracts each record's mean before applying the periodic Hann window `w[n] = (1 − cos(2πn/M)) / 2` for `n = 0, …, M − 1`. This prevents the single-ended ADC's DC offset from leaking into nearby bins.

[calculateAdcDynamicMetrics](function/calculateAdcDynamicMetrics.m) excludes DC and counts Nyquist once. The full-scale sine reference is `sum(w) × 2ᴺ / 4` for an N-bit ADC. With no window it reduces to `M × 2ᴺ / 4`, following Appendix A of *Understanding Delta-Sigma Data Converters*.

The fundamental occupies one bin without a window and three bins with Hann. Bin 63 is MATLAB element 64. Keep the entire group away from DC and Nyquist when comparing windows. The remaining non-DC bins include harmonics, so the ratio reported by `calculateSNR` is SNDR.

Richard Schreier’s [Delta Sigma Toolbox](https://www.mathworks.com/matlabcentral/fileexchange/19-delta-sigma-toolbox) supplies [calculateSNR](function/calculateSNR.m) and [dbv](function/dbv.m). The functions come from [release 2016.1](https://www.mathworks.com/matlabcentral/mlc-downloads/downloads/submissions/19/versions/7/download/zip) under the [included license](function/license.txt). The project adapts `calculateSNR` to take the signal and noise norms along the first dimension. It preserves the other dimensions. `dbv` converts amplitude ratios to decibels.

## Analyze multiple records

Pass a row or column vector for a single record. For multiple records, put samples along the first dimension of `adcCode`. Each remaining dimension can represent an ADC, a Monte Carlo run or another test condition. All records share the sampling rate, resolution, FFT length, input bin and window.

| Data | One record | 1,000 records | 10 ADCs × 5 runs × 20 conditions |
| --- | --- | --- | --- |
| `adcCode` | 256 × 1 | 256 × 1,000 | 256 × 10 × 5 × 20 |
| `powerDBFS` | 129 × 1 | 129 × 1,000 | 129 × 10 × 5 × 20 |
| `sndr` and `enob` | Scalar | 1 × 1,000 | 1 × 10 × 5 × 20 |

The frequency axis and input frequency are shared. The testbench and plot use a single record. After running the testbench, try this example with repeated copies of the output codes.

```matlab
codes = repmat( adcCode, [ 1, 10, 5, 20 ] );
metrics = calculateAdcDynamicMetrics( p, samples, codes );
size( metrics.sndr )
```

The result is `[ 1, 10, 5, 20 ]`. Replace the copies with independent records to analyze Monte Carlo data.
