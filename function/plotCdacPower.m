function plotCdacPower( result )
  layout = createFigure( "CDAC reference energy", 1, 1 );
  info = sprintf( 'Full-code ramp   |   %.4g MS/s   |   Mean %.4f pJ   |   Power %.4f \\muW', ...
    result.fs / 1e6, result.meanEnergy * 1e12, result.power * 1e6 );
  subtitle( layout, info, 'FontName', 'Arial', 'FontSize', 15, 'FontWeight', 'bold' );

  ax = nexttile( layout );
  plot( result.code, result.energy * 1e12 );
  title( 'Switching energy per conversion', 'FontWeight', 'bold' );
  xlabel( 'Output code' );
  ylabel( 'Energy (pJ)' );
  ax.FontSize = 20;

  exportFigure( layout, "cdac-power" );
end
