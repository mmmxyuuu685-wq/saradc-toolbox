function generateFigures()
  types = configSimulationTypes();

  for iMode = [ "Burst", "Continuous" ]
    types.mode = iMode;
    for iWaveform = [ "DC", "Sine", "Ramp" ]
      types.waveform = iWaveform;
      simulateTransientTest( types );
    end
  end

  simulateDynamicTest();
  simulateStaticTest();
  simulateCdacPower();
end
