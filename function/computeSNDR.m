function result = computeSNDR( p, sarADC )
  fftLen = p.precision.fftLen;
  toneIndex = p.types.toneBin + 1;

  %% one-sided spectrum
  code = sarADC.code - mean( sarADC.code );
  spectrum = fft( code ) / fftLen;
  binPower = abs( spectrum( 1 : fftLen / 2 + 1 ) ) .^ 2;
  binPower( 2 : end - 1 ) = 2 * binPower( 2 : end - 1 );

  fullScale = ( 2 ^ p.topology.adcResolution ) ^ 2 / 8;
  result.frequency = ( 0 : fftLen / 2 ).' * p.precision.fs / fftLen;
  result.powerDBFS = 10 * log10( binPower / fullScale );

  %% dynamic performance
  result.signal = binPower( toneIndex );
  binPower( [ 1, toneIndex ] ) = 0;
  result.residual = sum( binPower );

  result.sndr = 10 * log10( result.signal / result.residual );
  result.sfdr = 10 * log10( result.signal / max( binPower ) );
  result.enob = ( result.sndr - 1.76 - p.types.levelDBFS ) / 6.02;
end
