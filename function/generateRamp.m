function vIn = generateRamp( p, block )
  sample = round( block.time * p.precision.fs );
  span = p.supply.vRefP - p.supply.vRefN;
  vIn = p.supply.vRefN + span * ( sample + 0.5 ) / block.numSamples;
end
