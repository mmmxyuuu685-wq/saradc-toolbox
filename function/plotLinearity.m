function plotLinearity( p, result )
  numCodes = 2 ^ p.topology.adcResolution;
  layout = createFigure( "Static DNL and INL", 2, 1 );
  title( layout, 'SINE HISTOGRAM LINEARITY', 'FontName', 'Arial', 'FontSize', 20, 'FontWeight', 'bold' );
  names = [ "DNL", "INL" ];
  values = { result.dnl, result.inl };
  ticks = ( 1 : 3 ) * numCodes / 4;

  for iMetric = 1 : 2
    metric = values{ iMetric };
    lastCode = numel( metric );
    ax = nexttile( layout );
    plot( 1 : lastCode, metric, 'k' );
    xlabel( 'DIGITAL OUTPUT CODE' );
    ylabel( names( iMetric ) + " (LSB)" );
    ylim( [ -1, 1 ] );
    yticks( -1 : 0.5 : 1 );
    xticks( [ 1, ticks( ticks > 1 & ticks < lastCode ), lastCode ] );
    ax.FontSize = 20;

    label = sprintf( '%s = %+.4f / %+.4f', names( iMetric ), max( metric ), min( metric ) );
    text( 0.98, 0.94, label, 'Units', 'normalized', 'HorizontalAlignment', 'right', ...
      'VerticalAlignment', 'top', 'FontName', 'Arial', 'FontSize', 18, 'FontWeight', 'bold', ...
      'BackgroundColor', 'white', 'EdgeColor', 'black', 'Margin', 6 );
  end

  exportFigure( layout, "static-linearity" );
end
