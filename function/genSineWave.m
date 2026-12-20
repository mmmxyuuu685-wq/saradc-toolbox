function data = genSineWave( p, toneBin )
  cycles = toneBin * ( 0 : p.fftLen - 1 ).' / p.fftLen;
  data = p.vCM + p.inputAmplitude * sinpi( 2 * cycles );
end
