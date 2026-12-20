function toneBin = genToneBin( fftLen )
  toneBin = 2 * randi( fftLen / 4 ) - 1;
end
