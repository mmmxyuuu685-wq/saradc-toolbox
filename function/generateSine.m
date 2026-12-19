function vIn = generateSine( stimulus, block )
  phase = 2 * pi * stimulus.frequency * block.time;
  vIn = stimulus.center + stimulus.amplitude * sin( phase );
end
