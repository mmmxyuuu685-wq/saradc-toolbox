# SAR ADC Toolbox

This MATLAB project runs a dynamic test on an ideal, single-ended SAR ADC. A conventional binary-weighted (CBW) capacitor array samples the input on its bottom plates. The testbench converts one coherent sine record and reports SNDR, SFDR and ENOB.

## Run the test

Open the folder containing this README in MATLAB. Save any workspace variables you need first. The [testbench script](testbench/simulateDynamicTest.m) starts with `clear`.

```matlab
run( 'testbench/simulateDynamicTest.m' )
```

The script prints `dynamicMetrics`, leaves the conversion results in the workspace and writes a 300 DPI [spectrum](drawing/dynamic-psd.png). Each run replaces that PNG. The project was tested with MATLAB R2024b and includes the two required Delta Sigma Toolbox functions.

## Change the test conditions

Edit [configDynamicTest.m](sim-config/configDynamicTest.m) and rerun the script. The configuration returns a single structure, `p`.

| Field | Default | Meaning |
| --- | ---: | --- |
| `adcResolution` | 10 | Bits per conversion |
| `unitCap` | 10 fF | Capacitance of one unit, in farads |
| `vRef` | 1 V | Upper reference. The lower rail is ground. |
| `fs` | 10 MS/s | Sampling rate in Hz |
| `fftLen` | 16,384 | Samples per record. Use a power of two. |
| `randomFreqOn` | `false` | Set to `true` to select a new random odd bin on each run. |
| `toneBin` | 103 | Input cycles per record in fixed mode |
| `levelDBFS` | −1 dBFS | Input sine level relative to a peak amplitude of `vRef / 2` |

Choose a positive odd bin below `fftLen / 2`. The actual frequency is `samples.toneBin × fs / fftLen`. The default input completes 103 cycles at **62,866.2109375 Hz**. The configuration derives the sine offset, peak amplitude and ideal DAC weights.

## How the code fits together

[![Dynamic test from configuration through the sample loop to the output spectrum](drawing/saradc-toolbox.png)](drawing/saradc-toolbox.drawio)

[Edit the architecture in diagrams.net](drawing/saradc-toolbox.drawio) · [MATLAB coding style](coding-style/coding-style.md)

1. **Prepare the record.** [genSamples](function/genSamples.m) selects the configured bin or calls [genToneBin](function/genToneBin.m). [genSineWave](function/genSineWave.m) produces the input voltages. [genCbwCDAC](function/genCbwCDAC.m) builds one array for the whole record.
2. **Convert one sample.** The only model, [cbwSarADC](models/cbwSarADC.m), tries bits from MSB to LSB. [computeCDAC](function/computeCDAC.m) evaluates the trial voltage, [compareVoltage](function/compareVoltage.m) compares it with ground and [updateSAR](function/updateSAR.m) retains the accepted capacitor fraction.
3. **Reconstruct one voltage.** The script stores the decision row and passes it to [idealDAC](function/idealDAC.m). After all samples have been converted, [measureDynamicPerformance](function/measureDynamicPerformance.m) analyzes the reconstructed voltages. [plotDynamicPerformance](function/plotDynamicPerformance.m) draws and exports the spectrum.

| Workspace variable | Default size | Contents |
| --- | --- | --- |
| `samples.data` | 16,384 × 1 | Input voltage in V |
| `conversionResult` | 16,384 × 10 | One row per sample, MSB first |
| `idealDacOutput` | 16,384 × 1 | Reconstructed voltage in V |
| `dynamicMetrics.frequency` | 8,193 × 1 | Bin frequencies in Hz, from DC through Nyquist |
| `dynamicMetrics.powerDBFS` | 8,193 × 1 | Power per bin in dBFS |

## One conversion

![Four-bit CBW SAR ADC sampling the input with the top plate grounded](drawing/ideal-cbw.png)

In the four-bit example, the capacitor weights are `[8, 4, 2, 1, 1]`. The last unit is the dummy capacitor. All bottom plates sample the input. When the top plate floats and the bottom plates switch to ground, the top-plate voltage becomes `−Vin`. The dummy stays grounded during conversion.

Each trial connects one more bit capacitor to the reference. The comparator keeps the bit when `Vref × trialRatio − Vin ≤ 0`. At 0.68 V with a 1 V reference, the four decisions are **1010**, so the ideal DAC returns **10/16 V = 0.625 V**. The first transition occurs at one LSB.

## Read the spectrum

![Output power spectrum for a 10-bit SAR ADC at 10 MS/s](drawing/dynamic-psd.png)

| Result | Default value | Interpretation |
| --- | ---: | --- |
| `dynamicMetrics.inputFrequency` | 62.8662 kHz | Frequency of the selected bin, stored in Hz |
| `dynamicMetrics.sndr` | 60.9532 dB | Fundamental relative to all other non-DC bins, including harmonics |
| `dynamicMetrics.sfdr` | 82.0332 dBc | Fundamental relative to the largest non-DC spur |
| `dynamicMetrics.enob` | 9.9989 bits | Effective resolution corrected for the input level |

The test follows the FFT example in Appendix B of *Understanding Delta-Sigma Data Converters*. MATLAB's `fft` transforms the record. With coherent sampling and no window, the fundamental occupies one bin. DC occupies the first array element and is set to zero. Bin 103 is therefore MATLAB element 104. The Nyquist bin is counted once.

Richard Schreier's [Delta Sigma Toolbox](https://www.mathworks.com/matlabcentral/fileexchange/19-delta-sigma-toolbox) supplies [calculateSNR](function/private/calculateSNR.m) and [dbv](function/private/dbv.m). The project includes these two unmodified files from [release 2016.1](https://www.mathworks.com/matlabcentral/mlc-downloads/downloads/submissions/19/versions/7/download/zip) with their [license](function/private/license.txt). MATLAB resolves them through `function/private/`.

`calculateSNR( spectrum, samples.toneBin, 0 )` counts only the fundamental as signal. Harmonics stay in the denominator, so the result is SNDR. `dbv` converts the normalized spectrum to dBFS. SFDR is the difference between the fundamental and the largest spur in dB. The level correction gives `ENOB = (SNDR − 1.76 − levelDBFS) / 6.02`.
