function vTop = computeCDAC( supply, stimulus, ratio )
  vTop = - ( stimulus.vIn - supply.vRefN ) + ( supply.vRefP - supply.vRefN ) * ratio;
end
