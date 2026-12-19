function result = simulateDynamicTest()
  %% configuration
  p.types = configSimulationTypes();
  p.supply = configPowerSupply();
  p.precision = configSimulationPrecision();
  p.topology = configCdacTopology();
  CDAC = generateCDAC( p.topology );

  %% coherent sine
  fs = p.precision.fs;
  fftLen = p.precision.fftLen;
  span = p.supply.vRefP - p.supply.vRefN;
  block.source = "Sine";
  block.time = ( 0 : fftLen - 1 ).' / fs;
  block.frequency = p.types.toneBin * fs / fftLen;
  block.amplitude = span / 2 * 10 ^ ( p.types.levelDBFS / 20 );
  stimulus = generateStimuli( p, block );
  sarADC = abstractSarADC( p, stimulus, CDAC );

  %% spectrum
  result = computeSNDR( p, sarADC );
  result.fs = fs;
  result.toneBin = p.types.toneBin;
  result.inputFrequency = stimulus.frequency;
  result.code = sarADC.code;
  plotDynamicPSD( result );
end
