function state = updateSAR( state, keep, bitRatio )
  state.code = 2 * state.code + keep;
  state.ratio = state.ratio + bitRatio * keep;
end
