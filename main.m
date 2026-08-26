%% DTMF Signal Generation
clear;
clc;
close all;

reset(groot);  
set(groot, 'defaultFigureVisible', 'on');

%% Sampling Parameters
Fs = 8000;
durationSeconds = 0.5;

t = 0:1/Fs:durationSeconds-1/Fs;

%% DTMF Tone Generation
lowFrequencyHz = 770;
highFrequencyHz = 1336;

lowTone = sin(2*pi*lowFrequencyHz*t);
highTone = sin(2*pi*highFrequencyHz*t);
dtmfSignal = lowTone + highTone;

% Normalise the signal to the range [-1, 1].
dtmfSignal = dtmfSignal / max(abs(dtmfSignal));

%% Time-Domain Visualisation
plotDurationSeconds = 0.02;
numPlotSamples = round(plotDurationSeconds * Fs);

figure;

plot( ...
    t(1:numPlotSamples) * 1000, ...
    dtmfSignal(1:numPlotSamples) ...
);

xlabel("Time (ms)");
ylabel("Amplitude");
title("DTMF Signal for Digit 5");
grid on;

%% Audio Playback
sound(dtmfSignal, Fs);

%% Frequency-Domain Analysis
N = length(dtmfSignal);

signalFFT = fft(dtmfSignal);

magnitudeSpectrum = abs(signalFFT) / N; % normalised

halfN = floor(N/2) + 1;
singleSidedSpectrum = magnitudeSpectrum(1:halfN);
singleSidedSpectrum(2:end-1) = ...
    2 * singleSidedSpectrum(2:end-1);

frequencyAxis = (0:halfN-1) * Fs / N;

%% Detect Peak Frequencies

[sortedAmplitudes, sortedIndices] = ...
    sort(singleSidedSpectrum, "descend");

detectedFrequency1 = frequencyAxis(sortedIndices(1));
detectedFrequency2 = frequencyAxis(sortedIndices(2));

fprintf( ...
    "Detected frequencies: %.0f Hz and %.0f Hz\n", ...
    detectedFrequency1, ...
    detectedFrequency2 ...
);

%% Plot Frequency Spectrum

figure;

plot(frequencyAxis, singleSidedSpectrum);

hold on;

plot( ...
    detectedFrequency1, ...
    sortedAmplitudes(1), ...
    "x" ...
);

plot( ...
    detectedFrequency2, ...
    sortedAmplitudes(2), ...
    "x" ...
);

xlabel("Frequency (Hz)");
ylabel("Amplitude");
title("Frequency Spectrum of DTMF Digit 5");

xlim([0 2000]); % DTMF frequencies are below 2 kHz

grid on;

hold off;