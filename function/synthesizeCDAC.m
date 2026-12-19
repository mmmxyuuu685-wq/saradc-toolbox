function cap = synthesizeCDAC( topology )
  cap = topology.unitCap * [ 2 .^ ( topology.adcResolution - 1 : -1 : 0 ) , 1 ];
end
