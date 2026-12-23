function capArray = genCbwCDAC( p )
  arrayExponent = [ p.adcResolution - 1 : -1 : 0, 0 ];
  capWeight = p.radix .^ arrayExponent;
  capArray = p.unitCap * capWeight;
end
