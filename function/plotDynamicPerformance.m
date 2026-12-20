function plotDynamicPerformance( metrics )
  fig = figure( 'Name', 'Dynamic power spectrum', 'NumberTitle', 'off', 'Color', 'w' );
  fig.Position( 3 : 4 ) = [ 1050, 660 ];
  set( fig, 'DefaultAxesFontName', 'Arial', 'DefaultAxesFontWeight', 'bold' );
  set( fig, 'DefaultAxesFontSize', 20, 'DefaultAxesLineWidth', 1 );

  frequency = metrics.frequency / 1e6;

  %% power spectrum
  stem( frequency, metrics.powerDBFS, 'b', 'Marker', 'none', 'LineWidth', 2.5, 'BaseValue', -140 );
  title( 'OUTPUT POWER SPECTRUM', 'FontWeight', 'bold' );
  xlabel( 'FREQUENCY (MHz)' );
  ylabel( 'POWER (dBFS)' );
  xlim( [ 0, frequency( end ) ] );
  ylim( [ -140, 5 ] );
  xticks( linspace( 0, frequency( end ), 6 ) );
  yticks( -140 : 20 : 0 );
  grid on
  set( gca, 'GridLineStyle', '--', 'TickDir', 'out' );

  %% performance labels
  labelX = frequency( end ) * [ 0.2, 0.5, 0.8 ];
  [ ~, nearest ] = min( abs( labelX - metrics.inputFrequency / 1e6 ) );
  labelX( nearest ) = [];

  enob = sprintf( 'ENOB: %.2f bit', metrics.enob );
  sfdr = sprintf( 'SFDR: %.2f dBc', metrics.sfdr );
  text( labelX, [ -28, -28 ], { enob, sfdr }, 'HorizontalAlignment', 'center', ...
    'FontName', 'Arial', 'FontSize', 19, 'FontWeight', 'bold', ...
    'BackgroundColor', 'white', 'EdgeColor', 'black', 'Margin', 8 );

  %% export figure
  root = fileparts( fileparts( mfilename( 'fullpath' ) ) );
  file = fullfile( root, 'drawing', 'dynamic-psd.png' );
  exportgraphics( fig, file, 'Resolution', 300, 'BackgroundColor', 'white' );
end
