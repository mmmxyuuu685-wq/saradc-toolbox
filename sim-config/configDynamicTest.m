function p = configDynamicTest()
  %% single-ended CBW SAR ADC
  p.adcResolution = 10;
  p.fs = 10e6;
  p.unitCap = 10e-15;
  p.vRef = 1;
  p.dacWeights = 2 .^ ( -1 : -1 : -p.adcResolution ).';

  %% coherent sampling
  p.fftLen = 16384;
  p.randomFreqOn = false;
  p.toneBin = 103;
  p.levelDBFS = -1;
  p.vCM = p.vRef / 2;
  p.inputAmplitude = p.vRef / 2 * 10 ^ ( p.levelDBFS / 20 );
end
