function dynamicMetrics = calculateAdcDynamicMetrics( p, samples, adcCode )
  if isrow( adcCode )
    adcCode = adcCode.';
  end

  switch p.window
    case 'Hann'
      [ adcCode, windowSum ] = windowingHann( p, adcCode );
      nSig = 1;
    case 'None'
      adcCode = double( adcCode );
      windowSum = size( adcCode, 1 );
      nSig = 0;
  end

  %% one-sided spectrum relative to a full-scale sine
  codeSize = size( adcCode );
  spectrum = fft( adcCode, [], 1 ) ./ ( windowSum * 2 ^ p.adcResolution / 4 );
  spectrum = spectrum( 1 : p.fftLen / 2 + 1, : );
  spectrum( 1, : ) = 0;
  spectrum( end, : ) = spectrum( end, : ) / sqrt( 2 );
  spectrum = reshape( spectrum, [ p.fftLen / 2 + 1, codeSize( 2 : end ) ] );
  dynamicMetrics.frequency = ( 0 : p.fftLen / 2 ).' * p.fs / p.fftLen;
  dynamicMetrics.powerDBFS = dbv( spectrum );

  %% coherent fundamental
  toneIndex = samples.toneBin + 1;
  dynamicMetrics.inputFrequency = dynamicMetrics.frequency( toneIndex );
  dynamicMetrics.sndr = calculateSNR( spectrum, samples.toneBin, nSig );
  dynamicMetrics.enob = ( dynamicMetrics.sndr - 1.76 ) ./ 6.02;
end
