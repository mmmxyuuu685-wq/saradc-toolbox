function result = computeLinearity( p, stimulus, sarADC )
  numCodes = 2 ^ p.topology.adcResolution;
  lsb = ( p.supply.vRefP - p.supply.vRefN ) / numCodes;

  switch stimulus.source
    case "Ramp"
      result.vIn = stimulus.vIn;
      result.code = sarADC.code;
      result.vRec = sarADC.vRec;
      result.error = stimulus.vIn - sarADC.vRec;

      edge = find( diff( result.error ) < 0 );
      result.transition = ( stimulus.vIn( edge ) + stimulus.vIn( edge + 1 ) ) / 2;
      result.transitionCode = sarADC.code( edge + 1 );
      result.dnl = diff( result.transition ) / lsb - 1;

    case "Sine"
      threshold = p.supply.vRefN + ( 1 : numCodes - 1 ).' * lsb;
      cdf = 0.5 + asin( ( threshold - stimulus.center ) / stimulus.amplitude ) / pi;

      result.expected = numel( sarADC.code ) * diff( [ 0; cdf; 1 ] );
      result.hits = accumarray( sarADC.code + 1, 1, [ numCodes, 1 ] );
      result.dnl = result.hits( 2 : end - 1 ) ./ result.expected( 2 : end - 1 ) - 1;
  end

  %% endpoint INL
  inl = [ 0; cumsum( result.dnl ) ];
  result.inl = inl - linspace( 0, inl( end ), numel( inl ) ).';
end
