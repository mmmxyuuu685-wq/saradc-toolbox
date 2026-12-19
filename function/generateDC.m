function vIn = generateDC( types, block )
  vIn = repmat( types.dcLevel, size( block.time ) );
end
