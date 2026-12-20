function vTop = computeCDAC( sample, p, trialRatio )
  vTop = p.vRef * trialRatio - sample;
end
