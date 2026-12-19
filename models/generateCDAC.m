function CDAC = generateCDAC( topology )
  CDAC.cap = synthesizeCDAC( topology );
  CDAC.totalCap = sum( CDAC.cap );
  CDAC.ratio = CDAC.cap / CDAC.totalCap;
end
