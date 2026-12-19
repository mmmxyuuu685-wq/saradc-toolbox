function stimulus = generateStimuli( p, block )
  stimulus.source = block.source;
  stimulus.traceIndex = [];

  switch block.source
    case "DC"
      stimulus.vIn = generateDC( p.types, block );

    case "Ramp"
      stimulus.vIn = generateRamp( p, block );

    case "Sine"
      stimulus.center = ( p.supply.vRefP + p.supply.vRefN ) / 2;
      stimulus.frequency = block.frequency;
      stimulus.amplitude = block.amplitude;
      stimulus.vIn = generateSine( stimulus, block );
  end
end
