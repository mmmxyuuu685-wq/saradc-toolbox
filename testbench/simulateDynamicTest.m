clear
clc
format long g

%% load simulation configuration
root = fileparts( fileparts( mfilename( 'fullpath' ) ) );
addpath( fullfile( root, 'sim-config' ), fullfile( root, 'models' ), fullfile( root, 'function' ) )
p = configDynamicTest();

%% allocate conversion results
conversionResult = nan( p.fftLen, p.adcResolution );
idealDacOutput = nan( p.fftLen, 1 );

%% generate samples and CDAC
samples = genSamples( p );
capArray = genCbwCDAC( p );

%% convert one sample at a time
for iSample = 1 : p.fftLen
  sample = samples.data( iSample );
  conversionResult( iSample, : ) = cbwSarADC( sample, p, capArray );
  idealDacOutput( iSample ) = idealDAC( conversionResult( iSample, : ), p );
end

%% measure dynamic performance
dynamicMetrics = measureDynamicPerformance( p, samples, idealDacOutput );
disp( dynamicMetrics )
plotDynamicPerformance( dynamicMetrics )
