%% DTMF Signal Generation
clear;
clc;
close all;

reset(groot);  
set(groot, 'defaultFigureVisible', 'on');

%% Sampling Parameters
Fs = 8000;
toneDurationSeconds = 0.5;
pauseDurationSeconds = 0.1;

numToneSamples = round(toneDurationSeconds * Fs);
numPauseSamples = round(pauseDurationSeconds * Fs);

toneTime = (0:numToneSamples-1) / Fs;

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

%% Select Key Sequence
selectedKeys = ["1", "5", "9", "D"];
numKeys = length(selectedKeys);


%% Prepare Multi-Key Signal
numSignalSamples = ...
    numKeys * numToneSamples + ...
    (numKeys - 1) * numPauseSamples;

dtmfSignal = zeros(1, numSignalSamples);
writeIndex = 1;

segmentStartSamples = zeros(1, numKeys);
segmentEndSamples = zeros(1, numKeys);

for keyIndex = 1:numKeys
    currentKey = selectedKeys(keyIndex);
    [row, column] = find(keypad == currentKey);

    lowFrequencyHz = lowFrequenciesHz(row);
    highFrequencyHz = highFrequenciesHz(column);

    lowTone = sin(2*pi*lowFrequencyHz*toneTime);
    highTone = sin(2*pi*highFrequencyHz*toneTime);

    toneSignal = lowTone + highTone;
    % Normalise the signal to the range [-1, 1].
    toneSignal = toneSignal / max(abs(toneSignal));

    startSample = writeIndex;
    endSample = startSample + numToneSamples -1;
    
    segmentStartSamples(keyIndex) = startSample;
    segmentEndSamples(keyIndex) = endSample;

    dtmfSignal(startSample:endSample) = toneSignal;

    writeIndex = endSample + 1;

    if keyIndex < numKeys
        writeIndex = writeIndex + numPauseSamples;
    end
end

%% Time-Domain Visualisation
sequenceTime = (0:length(dtmfSignal)-1) / Fs;

figure;

plot( ...
    sequenceTime, ...
    dtmfSignal ...
);

xlabel("Time (s)");
ylabel("Amplitude");
title("Multi-Key DTMF Signal");
grid on;

%% Audio Playback

sound(dtmfSignal, Fs);

%% ------------------------------- DECODING -------------------------------

%% Prepare Frequency-Domain Analysis

N = numToneSamples;

halfN = floor(N/2) + 1;

frequencyAxis = ...
    (0:halfN-1) * Fs / N;


%% Find DTMF Frequency Bins

% Find the FFT bin closest to each valid low DTMF frequency.
lowFrequencyIndices = zeros(size(lowFrequenciesHz));

for i = 1:length(lowFrequenciesHz)

    targetFrequencyHz = lowFrequenciesHz(i);

    [~, closestIndex] = min( ...
        abs(frequencyAxis - targetFrequencyHz) ...
    );

    lowFrequencyIndices(i) = closestIndex;

end

% Find the FFT bin closest to each valid high DTMF frequency.
highFrequencyIndices = zeros(size(highFrequenciesHz));

for i = 1:length(highFrequenciesHz)

    targetFrequencyHz = highFrequenciesHz(i);

    [~, closestIndex] = min( ...
        abs(frequencyAxis - targetFrequencyHz) ...
    );

    highFrequencyIndices(i) = closestIndex;

end


%% Prepare Decoding Results

detectedKeys = strings(1, numKeys);
detectedLowFrequenciesHz = zeros(1, numKeys);
detectedHighFrequenciesHz = zeros(1, numKeys);


%% Decode Each Segment

for keyIndex = 1:numKeys

    %% Extract Current Segment

    startSample = segmentStartSamples(keyIndex);
    endSample = segmentEndSamples(keyIndex);

    toneSegment = ...
        dtmfSignal(startSample:endSample);


    %% Frequency-Domain Analysis

    signalFFT = fft(toneSegment);

    magnitudeSpectrum = ...
        abs(signalFFT) / N;

    singleSidedSpectrum = ...
        magnitudeSpectrum(1:halfN);

    singleSidedSpectrum(2:end-1) = ...
        2 * singleSidedSpectrum(2:end-1);


    %% Detect Low DTMF Frequency

    % Read the amplitude at the four valid low-frequency bins.
    lowFrequencyAmplitudes = ...
        singleSidedSpectrum(lowFrequencyIndices);

    % Find which valid low frequency has the largest amplitude.
    [detectedLowAmplitude, detectedLowIndex] = ...
        max(lowFrequencyAmplitudes);

    detectedLowFrequencyHz = ...
        lowFrequenciesHz(detectedLowIndex);


    %% Detect High DTMF Frequency

    % Read the amplitude at the four valid high-frequency bins.
    highFrequencyAmplitudes = ...
        singleSidedSpectrum(highFrequencyIndices);

    % Find which valid high frequency has the largest amplitude.
    [detectedHighAmplitude, detectedHighIndex] = ...
        max(highFrequencyAmplitudes);

    detectedHighFrequencyHz = ...
        highFrequenciesHz(detectedHighIndex);


    %% Decode DTMF Key

    detectedKey = keypad( ...
        detectedLowIndex, ...
        detectedHighIndex ...
    );

    detectedKeys(keyIndex) = detectedKey;

    detectedLowFrequenciesHz(keyIndex) = ...
    detectedLowFrequencyHz;

    detectedHighFrequenciesHz(keyIndex) = ...
    detectedHighFrequencyHz;

end
%%
decodedSequence = join(detectedKeys, "");
selectedSequence = join(selectedKeys, "");

%% Display Decoding Results
fprintf("Selected sequence: %s\n", selectedSequence);
fprintf("Decoded sequence:  %s\n", decodedSequence);
fprintf("\n");

for keyIndex = 1:numKeys

    fprintf( ...
        "Segment %d: %s -> %.0f Hz + %.0f Hz\n", ...
        keyIndex, ...
        detectedKeys(keyIndex), ...
        detectedLowFrequenciesHz(keyIndex), ...
        detectedHighFrequenciesHz(keyIndex) ...
    );

end


if all(detectedKeys == selectedKeys)
    fprintf("Result: all keys decoded correctly.\n");
else
    fprintf("Result: decoding error detected.\n");
end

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
        "Frequency Spectrum of Final DTMF Key %s", ...
        detectedKeys(end) ...
    ) ...
);

xlim([0 2000]); % DTMF frequencies are below 2 kHz

grid on;

hold off;
