clear
clc
format long g

%% load simulation configuration
addpath( '../sim-config', '../models', '../function' )
p = configCbwSarAdcDynamicTest();

%% allocate conversion results
conversionResult = nan( p.fftLen, p.adcResolution );

%% generate samples and CDAC
samples = genSamples( p );
capArray = genCbwCDAC( p );

%% convert one sample at a time
for iSample = 1 : p.fftLen
  sample = samples.data( iSample );
  conversionResult( iSample, : ) = cbwSarADC( sample, p, capArray );
end

%% calculate dynamic metrics
adcCode = bit2int( conversionResult.', p.adcResolution ).';
dynamicMetrics = calculateAdcDynamicMetrics( p, samples, adcCode );
disp( dynamicMetrics )
plotDynamicPerformance( p, dynamicMetrics )
