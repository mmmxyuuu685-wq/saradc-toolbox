function capArray = genCbwCDAC( p )
  capArray.cap = p.unitCap * [ 2 .^ ( p.adcResolution - 1 : -1 : 0 ), 1 ];
  capArray.ratio = capArray.cap / ( 2 ^ p.adcResolution * p.unitCap );
end
