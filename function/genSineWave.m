function data = genSineWave( p, toneBin )
  cycles = toneBin * ( 0 : p.fftLen - 1 ).' / p.fftLen;
  phases = 2 * pi * cycles;
  data = p.vRef / 2 * ( 1 + sin( phases ) );
end
