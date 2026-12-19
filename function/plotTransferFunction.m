function plotTransferFunction( p, result )
  numCodes = 2 ^ p.topology.adcResolution;
  vRef = [ p.supply.vRefN, p.supply.vRefP ];
  vIn = [ vRef( 1 ); result.transition; vRef( 2 ) ];
  code = [ result.code( 1 ); result.transitionCode; result.code( end ) ];

  layout = createFigure( "ADC transfer function", 1, 1 );
  ax = nexttile( layout );

  simulated = stairs( vIn, code );
  hold on
  ideal = plot( vRef, [ 0, numCodes ], 'k--' );
  hold off

  title( 'ADC TRANSFER FUNCTION', 'FontWeight', 'bold' );
  xlabel( 'Analog input voltage (V)' );
  ylabel( 'Digital output code' );
  xlim( vRef );
  xticks( linspace( vRef( 1 ), vRef( 2 ), 6 ) );
  yticks( 0 : max( 1, numCodes / 8 ) : numCodes );
  ax.FontSize = 20;
  legend( [ ideal, simulated ], [ "Ideal linear response", "Simulated SAR ADC" ], ...
    'Location', 'northwest' );

  exportFigure( layout, "transfer-function" );
end
