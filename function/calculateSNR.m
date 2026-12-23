function snr = calculateSNR( hwfft , f , nsig )
  % snr = calculateSNR( hwfft , f , nsig = 1 ) Estimate the signal-to-noise ratio, 
  % given the in-band bins of a ( Hann-windowed ) fft and 
  % the location of the input signal ( f > 0 ).
  % For nsig = 1, the input tone is contained in hwfft ( f : f + 2 ); 
  % this range is appropriate for a Hann-windowed fft.
  % Each increment in nsig adds a bin to either side.
  % The SNR is expressed in dB.
  if nargin < 3
    nsig = 1;
  end
  if isrow( hwfft )
    hwfft = hwfft.';
  end
  fftSize = size( hwfft );
  signalBins = f - nsig + 1 : f + nsig + 1;
  signalBins = signalBins( signalBins > 0 );
  signalBins = signalBins( signalBins <= fftSize( 1 ) );
  s = vecnorm( hwfft( signalBins , : ) , 2 , 1 );
  noiseBins = 1 : fftSize( 1 );
  noiseBins( signalBins ) = [];
  n = vecnorm( hwfft( noiseBins , : ) , 2 , 1 );
  snr = dbv( s ./ n );
  snr( n == 0 ) = Inf;
  snr = reshape( snr , [ 1 fftSize( 2 : end ) ] );
end

