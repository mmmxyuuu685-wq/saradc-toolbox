function result = simulateTransientTest( types )
  %% configuration
  selected = configSimulationTypes();
  if nargin == 0
    types = selected;
  end

  p.types = types;
  p.supply = configPowerSupply();
  p.precision = configSimulationPrecision();
  p.topology = configCdacTopology();
  CDAC = generateCDAC( p.topology );

  %% acquisition
  blockLen = p.precision.blockLen;
  numBlocks = 1;
  if types.mode == "Continuous"
    numBlocks = p.precision.numBlocks;
  end

  numSamples = blockLen * numBlocks;
  block.numSamples = numSamples;
  block.source = types.waveform;
  block.frequency = types.inputFrequency;
  block.amplitude = types.inputAmplitude;

  result.mode = types.mode;
  result.waveform = types.waveform;
  result.traceSample = p.precision.traceSample;
  result.lsb = ( p.supply.vRefP - p.supply.vRefN ) / 2 ^ p.topology.adcResolution;
  result.time = ( 0 : numSamples - 1 ).' / p.precision.fs;
  result.vIn = nan( numSamples, 1 );
  result.code = nan( numSamples, 1 );
  result.vRec = nan( numSamples, 1 );
  result.vTop = nan( 1, p.topology.adcResolution + 2 );

  %% conversion
  for iBlock = 1 : numBlocks
    sampleRange = ( iBlock - 1 ) * blockLen + ( 1 : blockLen );
    block.time = result.time( sampleRange );
    stimulus = generateStimuli( p, block );
    stimulus.traceIndex = find( sampleRange == result.traceSample );
    sarADC = abstractSarADC( p, stimulus, CDAC );

    result.vIn( sampleRange ) = stimulus.vIn;
    result.code( sampleRange ) = sarADC.code;
    result.vRec( sampleRange ) = reconstructVoltage( p, sarADC );

    if ~isempty( stimulus.traceIndex )
      result.vTop = sarADC.vTop;
    end
  end

  %% figures
  plotTransient( result );
  if types.mode == selected.mode && types.waveform == selected.waveform
    plotTopPlateWaveform( result );
  end
end
