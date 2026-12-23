function toneBin = genToneBin( fftLen )
  primeBins = primes( fftLen / 2 - 1 );
  primeBins( primeBins == 2 ) = [];
  toneBin = primeBins( randi( length( primeBins ) ) );
end
