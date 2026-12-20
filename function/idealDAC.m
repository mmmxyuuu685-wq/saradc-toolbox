function voltage = idealDAC( bits, p )
  voltage = p.vRef * ( bits * p.dacWeights );
end
