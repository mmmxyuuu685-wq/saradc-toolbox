function sarADC = abstractSarADC( p, stimulus, CDAC )
  numBits = p.topology.adcResolution;
  numSamples = numel( stimulus.vIn );
  traceIndex = stimulus.traceIndex;

  state.code = zeros( numSamples, 1 );
  state.ratio = zeros( numSamples, 1 );
  sarADC.cap = CDAC.cap;
  sarADC.decision = nan( numSamples, numBits );
  sarADC.vTop = [];

  if ~isempty( traceIndex )
    sarADC.vTop = nan( 1, numBits + 2 );
    sarADC.vTop( 1 ) = 0;
    sarADC.vTop( 2 ) = p.supply.vRefN - stimulus.vIn( traceIndex );
  end

  for iBit = 1 : numBits
    bitRatio = CDAC.ratio( iBit );
    trialRatio = state.ratio + bitRatio;
    vTop = computeCDAC( p.supply, stimulus, trialRatio );
    keep = compareVoltage( 0, vTop );
    state = updateSAR( state, keep, bitRatio );
    sarADC.decision( :, iBit ) = keep;

    if ~isempty( traceIndex )
      sarADC.vTop( iBit + 2 ) = vTop( traceIndex );
    end
  end

  sarADC.code = state.code;
end
