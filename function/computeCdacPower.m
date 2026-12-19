function result = computeCdacPower( p, sarADC )
  %% hold
  cap = sarADC.cap;
  totalCap = sum( cap );
  span = p.supply.vRefP - p.supply.vRefN;
  [ numSamples, numBits ] = size( sarADC.decision );

  bottom = repmat( p.supply.vRefN, numSamples, numel( cap ) );
  result.bitEnergy = nan( numSamples, numBits );

  %% switching energy
  for iBit = 1 : numBits
    previous = bottom;

    if iBit > 1
      bottom( :, iBit - 1 ) = p.supply.vRefN + span * sarADC.decision( :, iBit - 1 );
    end

    bottom( :, iBit ) = p.supply.vRefP;

    deltaBottom = bottom - previous;
    deltaTop = deltaBottom * cap.' / totalCap;
    charge = ( deltaBottom - deltaTop ) .* cap;
    result.bitEnergy( :, iBit ) = sum( bottom .* charge, 2 );
  end

  %% average power
  result.energy = sum( result.bitEnergy, 2 );
  result.meanEnergy = mean( result.energy );
  result.power = p.precision.fs * result.meanEnergy;
end