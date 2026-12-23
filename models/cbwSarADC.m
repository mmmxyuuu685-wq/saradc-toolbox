function bits = cbwSarADC( sample, p, capArray )
  bits = nan( 1, p.adcResolution );

  for iBit = 1 : p.adcResolution
    guess = bits;
    guess( iBit ) = 1;
    guess( iBit + 1 : end ) = 0;

    vTop = computeCDAC( capArray, p, sample, guess );
    bits( iBit ) = vTop <= 0;
  end
end
