function vTop = computeCDAC( capArray, p, sample, guess )
  cTot = sum( capArray );
  qSample = -cTot * sample;
  qDAC = dot( capArray( 1 : p.adcResolution ), guess ) * p.vRef;

  vTop = ( qSample + qDAC ) / cTot;
end
