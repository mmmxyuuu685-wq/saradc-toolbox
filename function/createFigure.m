function layout = createFigure( name, rows, columns )
  fig = figure( 'Name', name, 'NumberTitle', 'off', 'Color', 'w' );
  fig.Position( 3 : 4 ) = [ 1050, 440 + 220 * rows ];

  %% axes
  set( fig, 'DefaultAxesFontName', 'Arial', 'DefaultAxesFontSize', 16 );
  set( fig, 'DefaultAxesFontWeight', 'bold', 'DefaultAxesLineWidth', 1 );
  set( fig, 'DefaultAxesXGrid', 'on', 'DefaultAxesYGrid', 'on' );
  set( fig, 'DefaultAxesGridLineStyle', '--', 'DefaultAxesTickDir', 'out' );
  set( fig, 'DefaultAxesXLimitMethod', 'tight', 'DefaultAxesYLimitMethod', 'padded' );

  %% curves
  set( fig, 'DefaultAxesColorOrder', [ 0, 0, 1 ] );
  set( fig, 'DefaultLineLineWidth', 2.5, 'DefaultStairLineWidth', 2.5 );
  set( fig, 'DefaultStemLineWidth', 2.5, 'DefaultStemMarker', 'none' );

  layout = tiledlayout( fig, rows, columns, 'TileSpacing', 'compact' );
end
