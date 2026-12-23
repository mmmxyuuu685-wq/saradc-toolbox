function plotDynamicPerformance( p, metrics )
  fig = figure( 'Name', 'Dynamic power spectrum', 'NumberTitle', 'off', 'Color', 'w' );
  fig.Position( 3 : 4 ) = [ 1050, 660 ];
  set( fig, 'DefaultAxesFontName', 'Arial', 'DefaultAxesFontWeight', 'bold' );
  set( fig, 'DefaultAxesFontSize', 20, 'DefaultAxesLineWidth', 1 );

  frequency = metrics.frequency / 1e6;
  yMin = -120;

  %% power spectrum
  stem( frequency, metrics.powerDBFS, 'b', 'Marker', 'none', 'LineWidth', 2.5, 'BaseValue', yMin );
  title( sprintf( '%d-BIT CBW SAR ADC OUTPUT SPECTRUM', p.adcResolution ), 'FontWeight', 'bold' );
  xlabel( 'FREQUENCY (MHz)' );
  ylabel( 'POWER (dBFS)' );
  xlim( [ 0, frequency( end ) ] );
  ylim( [ yMin, 5 ] );
  xticks( linspace( 0, frequency( end ), 6 ) );
  yticks( yMin : 20 : 0 );
  grid on
  set( gca, 'GridLineStyle', '--', 'TickDir', 'out' );

  %% performance labels
  labelX = frequency( end ) * [ 0.2, 0.5, 0.8 ];
  [ ~, nearest ] = min( abs( labelX - metrics.inputFrequency / 1e6 ) );
  labelX( nearest ) = [];

  enob = sprintf( 'ENOB: %.2f bit', metrics.enob );
  sndr = sprintf( 'SNDR: %.2f dB', metrics.sndr );
  text( labelX, [ -28, -28 ], { enob, sndr }, 'HorizontalAlignment', 'center', ...
    'FontName', 'Arial', 'FontSize', 19, 'FontWeight', 'bold', ...
    'BackgroundColor', 'white', 'EdgeColor', 'black', 'Margin', 8 );

  %% export figure
  name = 'cbw-sar-adc-dynamic-psd';
  if ~strcmp( p.window, 'None' )
    window = replace( lower( p.window ), '^2', '-squared' );
    name = sprintf( '%s-%s', name, window );
  end

  root = fileparts( fileparts( mfilename( 'fullpath' ) ) );
  file = fullfile( root, 'drawing', [ name, '.png' ] );
  exportgraphics( fig, file, 'Resolution', 300, 'BackgroundColor', 'white' );
end
