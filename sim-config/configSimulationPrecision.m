function precision = configSimulationPrecision()
  precision.fs = 10e6;

  %% transient
  precision.blockLen = 128;
  precision.numBlocks = 3;
  precision.traceSample = 8;

  %% dynamic
  precision.fftLen = 16384;

  %% static
  precision.stepLSB = 0.01;
  precision.histLen = 2 ^ 20;
end
