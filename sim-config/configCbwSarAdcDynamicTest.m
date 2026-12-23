function p = configCbwSarAdcDynamicTest()
  %% single-ended CBW SAR ADC
  p.adcResolution = 10;
  p.fs = 10e6;
  p.unitCap = 1;
  p.vRef = 1;
  p.radix = 2;

  %% coherent sampling
  p.fftLen = 256;
  p.randomFreqOn = false;
  p.toneBin = 63;

  %% FFT window( None, Hann )
  p.window = 'Hann';
end
