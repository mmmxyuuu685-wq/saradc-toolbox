function exportFigure( layout, name )
  root = fileparts( fileparts( mfilename( 'fullpath' ) ) );
  file = fullfile( root, 'drawing', name + ".png" );

  drawnow
  exportgraphics( layout, file, 'Resolution', 300, 'BackgroundColor', 'white' );
end
