function plotDynamicPSD( result )
  frequency = result.frequency / 1e6;
  layout = createFigure( "Dynamic power spectrum", 1, 1 );
  ax = nexttile( layout );

  %% power spectrum
  stem( frequency, result.powerDBFS, 'BaseValue', -140 );
  title( 'OUTPUT POWER SPECTRUM', 'FontWeight', 'bold' );
  xlabel( 'FREQUENCY (MHz)' );
  ylabel( 'POWER (dBFS)' );
  xlim( [ 0, frequency( end ) ] );
  ylim( [ -140, 5 ] );
  xticks( linspace( 0, frequency( end ), 6 ) );
  yticks( -140 : 20 : 0 );
  ax.FontSize = 20;

  %% performance labels
  labelX = frequency( end ) * [ 0.2, 0.5, 0.8 ];
  [ ~, peakIndex ] = max( result.powerDBFS );
  [ ~, nearest ] = min( abs( labelX - frequency( peakIndex ) ) );
  labelX( nearest ) = [];

  enob = sprintf( 'ENOB: %.2f bit', result.enob );
  sfdr = sprintf( 'SFDR: %.2f dBc', result.sfdr );
  text( labelX, [ -28, -28 ], { enob, sfdr }, 'HorizontalAlignment', 'center', ...
    'FontName', 'Arial', 'FontSize', 19, 'FontWeight', 'bold', ...
    'BackgroundColor', 'white', 'EdgeColor', 'black', 'Margin', 8 );

  exportFigure( layout, "dynamic-psd" );
end
