function [ windowHannAdcCode , windowSum ] = windowingHann ( p , adcCode )
  windowHann = .5 * ( 1 - cos( 2 * pi * ( 0 : p.fftLen - 1 ).' / p.fftLen ) );
  adcCode = double( adcCode );
  windowHannAdcCode = ( adcCode - mean( adcCode, 1 ) ) .* windowHann;
  windowSum = sum( windowHann );
end