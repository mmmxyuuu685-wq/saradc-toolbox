function dynamicMetrics = measureDynamicPerformance( p, samples, idealDacOutput )
  %% one-sided spectrum relative to a full-scale sine
  spectrum = fft( idealDacOutput ) / ( p.fftLen * p.vRef / 4 );
  spectrum = spectrum( 1 : p.fftLen / 2 + 1 );
  spectrum( 1 ) = 0;
  spectrum( end ) = spectrum( end ) / sqrt( 2 );
  dynamicMetrics.frequency = ( 0 : p.fftLen / 2 ).' * p.fs / p.fftLen;
  dynamicMetrics.powerDBFS = dbv( spectrum );

  %% coherent fundamental
  toneIndex = samples.toneBin + 1;
  dynamicMetrics.inputFrequency = dynamicMetrics.frequency( toneIndex );
  dynamicMetrics.sndr = calculateSNR( spectrum, samples.toneBin, 0 );
  dynamicMetrics.enob = ( dynamicMetrics.sndr - 1.76 - p.levelDBFS ) / 6.02;

  %% largest spur
  spectrum( toneIndex ) = 0;
  dynamicMetrics.sfdr = dynamicMetrics.powerDBFS( toneIndex ) - dbv( max( abs( spectrum ) ) );
end
