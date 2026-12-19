function result = simulateStaticTest()
  %% configuration
  p.types = configSimulationTypes();
  p.supply = configPowerSupply();
  p.precision = configSimulationPrecision();
  p.topology = configCdacTopology();
  CDAC = generateCDAC( p.topology );
  numCodes = 2 ^ p.topology.adcResolution;
  span = p.supply.vRefP - p.supply.vRefN;
  fs = p.precision.fs;

  %% back-to-back ramp
  block.source = "Ramp";
  block.numSamples = round( numCodes / p.precision.stepLSB );
  block.time = ( 0 : block.numSamples - 1 ).' / fs;
  stimulus = generateStimuli( p, block );
  sarADC = abstractSarADC( p, stimulus, CDAC );
  sarADC.vRec = reconstructVoltage( p, sarADC );
  result.ramp = computeLinearity( p, stimulus, sarADC );

  %% sine histogram
  block.source = "Sine";
  block.numSamples = p.precision.histLen;
  block.time = ( 0 : block.numSamples - 1 ).' / fs;
  block.frequency = p.types.cycles * fs / block.numSamples;
  block.amplitude = span / 2 * ( 1 + p.types.overdrive );
  stimulus = generateStimuli( p, block );
  sarADC = abstractSarADC( p, stimulus, CDAC );
  result.histogram = computeLinearity( p, stimulus, sarADC );

  %% figures
  result.lsb = span / numCodes;
  plotTransferFunction( p, result.ramp );
  plotLinearity( p, result.histogram );
end
