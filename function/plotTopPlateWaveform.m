function plotTopPlateWaveform( result )
  vTop = result.vTop;
  numSteps = numel( vTop );
  low = min( vTop );
  high = max( vTop );
  margin = 0.08 * ( high - low );

  layout = createFigure( "CDAC top-plate waveform", 1, 1 );
  ax = nexttile( layout );

  stairs( 1 : numSteps + 1, [ vTop, vTop( end ) ] );
  yline( 0, 'k--', 'Layer', 'bottom' );
  xticks( 1 : numSteps );
  ylim( [ low - margin, high + 2 * margin ] );
  xlabel( 'Conversion progression (# step)' );
  ylabel( 'Top plate voltage (V)' );
  set( ax, 'YGrid', 'off', 'Box', 'off', 'FontSize', 20 );

  exportFigure( layout, "top-plate-waveform" );
end
