function samples = genSamples( p )
  if p.randomFreqOn
    samples.toneBin = genToneBin( p.fftLen );
  else
    samples.toneBin = p.toneBin;
  end

  samples.data = genSineWave( p, samples.toneBin );
end
