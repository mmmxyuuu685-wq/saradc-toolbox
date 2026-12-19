function plotTransient( result )
  time = result.time * 1e6;
  layout = createFigure( "Transient response", 3, 1 );

  info = sprintf( '%s   |   %s   |   %d samples', result.mode, result.waveform, numel( time ) );
  subtitle( layout, info, 'FontName', 'Arial', 'FontSize', 15, 'FontWeight', 'bold' );

  nexttile( layout );
  plot( time, result.vIn );
  title( 'SAMPLED INPUT' );
  xlabel( 'TIME (\mus)' );
  ylabel( 'VOLTAGE (V)' );

  nexttile( layout );
  stairs( time, result.code );
  title( 'SAR OUTPUT' );
  xlabel( 'TIME (\mus)' );
  ylabel( 'DIGITAL OUTPUT CODE' );

  nexttile( layout );
  stairs( time, result.vRec );
  title( 'IDEAL DAC RECONSTRUCTION' );
  xlabel( 'TIME (\mus)' );
  ylabel( 'VOLTAGE (V)' );

  name = lower( "transient-" + result.mode + "-" + result.waveform );
  exportFigure( layout, name );
end