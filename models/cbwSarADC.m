function bits = cbwSarADC( sample, p, capArray )
  bits = nan( 1, p.adcResolution );
  ratio = 0;

  for iBit = 1 : p.adcResolution
    trialRatio = ratio + capArray.ratio( iBit );
    vTop = computeCDAC( sample, p, trialRatio );
    bits( iBit ) = compareVoltage( 0, vTop );
    ratio = updateSAR( ratio, trialRatio, bits( iBit ) );
  end
end
