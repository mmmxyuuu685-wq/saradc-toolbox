function result = simulateCdacPower()
  %% configuration
  p.types = configSimulationTypes();
  p.supply = configPowerSupply();
  p.precision = configSimulationPrecision();
  p.topology = configCdacTopology();
  CDAC = generateCDAC( p.topology );

  %% full-code ramp
  block.source = "Ramp";
  block.numSamples = 2 ^ p.topology.adcResolution;
  block.time = ( 0 : block.numSamples - 1 ).' / p.precision.fs;
  stimulus = generateStimuli( p, block );
  sarADC = abstractSarADC( p, stimulus, CDAC );

  %% switching energy
  result = computeCdacPower( p, sarADC );
  result.fs = p.precision.fs;
  result.vIn = stimulus.vIn;
  result.code = sarADC.code;
  plotCdacPower( result );
end
