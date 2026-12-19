function vRec = reconstructVoltage( p, sarADC )
  lsb = ( p.supply.vRefP - p.supply.vRefN ) / 2 ^ p.topology.adcResolution;
  vRec = p.supply.vRefN + sarADC.code * lsb;
end
