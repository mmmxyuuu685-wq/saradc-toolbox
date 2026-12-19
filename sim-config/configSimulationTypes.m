function types = configSimulationTypes()
  %% transient
  types.mode = "Burst";
  types.waveform = "Sine";
  types.dcLevel = 0.68;
  types.inputFrequency = 156.25e3;
  types.inputAmplitude = 0.45;

  %% dynamic
  types.toneBin = 103;
  types.levelDBFS = -1;

  %% histogram
  types.overdrive = 0.01;
  types.cycles = 17;
end
