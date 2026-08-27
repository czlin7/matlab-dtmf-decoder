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

%% DTMF Frequency
% Standardization: ITU-T Recommendation Q.23
lowFrequenciesHz = [697, 770, 852, 941];
highFrequenciesHz = [1209, 1336, 1477, 1633];

%% DTMF Keypad Matrix
keypad = [
  "1" "2" "3" "A";
  "4" "5" "6" "B";
  "7" "8" "9" "C";
  "*" "0" "#" "D"
];

%% Select Key
selectedKey = "D";

%% Find Keypad Position
[row, column] = find(keypad == selectedKey);

%% Map Position to Frequencies

lowFrequencyHz = lowFrequenciesHz(row);
highFrequencyHz = highFrequenciesHz(column);

%% DTMF Tone Generation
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
title(sprintf("DTMF Signal for Key %s", selectedKey));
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

%% Detect DTMF Frequencies

% Find the FFT bin closest to each low DTMF frequency
lowFrequencyIndices = zeros(size(lowFrequenciesHz));

for i = 1:length(lowFrequenciesHz)
    targetFrequencyHz = lowFrequenciesHz(i);
    [~, closestIndex] = min( ...
        abs(frequencyAxis - targetFrequencyHz) ...
    );
    lowFrequencyIndices(i) = closestIndex;
end

% Get the spectrum amplitude at each valid low DTMF frequency.
lowFrequencyAmplitudes = ...
    singleSidedSpectrum(lowFrequencyIndices);

% Find which valid low frequency has the largest amplitude.
[detectedLowAmplitude, detectedLowIndex] = ...
    max(lowFrequencyAmplitudes);

detectedLowFrequencyHz = ...
    lowFrequenciesHz(detectedLowIndex);

% Find the FFT bin closest to each valid high DTMF frequency.
highFrequencyIndices = zeros(size(highFrequenciesHz));

for i = 1:length(highFrequenciesHz)
    targetFrequencyHz = highFrequenciesHz(i);
    [~, closestIndex] = min( ...
        abs(frequencyAxis - targetFrequencyHz) ...
    );
    highFrequencyIndices(i) = closestIndex;
end

% Get the spectrum amplitude at each valid high DTMF frequency.
highFrequencyAmplitudes = ...
    singleSidedSpectrum(highFrequencyIndices);

% Find which valid high frequency has the largest amplitude.
[detectedHighAmplitude, detectedHighIndex] = ...
    max(highFrequencyAmplitudes);

detectedHighFrequencyHz = ...
    highFrequenciesHz(detectedHighIndex);

%% Decode DTMF Digit
detectedKey = keypad( ...
    detectedLowIndex, ...
    detectedHighIndex ...
);

%% Display Detection Results

fprintf("Selected key: %s\n", selectedKey);

fprintf( ...
    "Detected low frequency: %.0f Hz\n", ...
    detectedLowFrequencyHz ...
);

fprintf( ...
    "Detected high frequency: %.0f Hz\n", ...
    detectedHighFrequencyHz ...
);

fprintf("Detected key: %s\n", detectedKey);

%% Plot Frequency Spectrum

figure;

plot(frequencyAxis, singleSidedSpectrum);

hold on;

plot( ...
    detectedLowFrequencyHz, ...
    detectedLowAmplitude, ...
    "x", ...
    "MarkerSize", 10, ...
    "LineWidth", 2 ...
);

plot( ...
    detectedHighFrequencyHz, ...
    detectedHighAmplitude, ...
    "x", ...
    "MarkerSize", 10, ...
    "LineWidth", 2 ...
);

xlabel("Frequency (Hz)");
ylabel("Amplitude");
title( ...
    sprintf( ...
        "Frequency Spectrum of DTMF Key %s", ...
        selectedKey ...
    ) ...
);

xlim([0 2000]); % DTMF frequencies are below 2 kHz

grid on;

hold off;