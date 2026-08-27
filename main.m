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

%% Generate Multi-Key Signal

for keyIndex = 1:numKeys

    currentKey = selectedKeys(keyIndex);

    [row, column] = find(keypad == currentKey);

    lowFrequencyHz = lowFrequenciesHz(row);
    highFrequencyHz = highFrequenciesHz(column);

    lowTone = ...
        sin(2*pi*lowFrequencyHz*toneTime);

    highTone = ...
        sin(2*pi*highFrequencyHz*toneTime);

    toneSignal = lowTone + highTone;

    % Normalise the signal to the range [-1, 1].
    toneSignal = ...
        toneSignal / max(abs(toneSignal));

    startSample = writeIndex;

    endSample = ...
        startSample + numToneSamples - 1;

    dtmfSignal(startSample:endSample) = ...
        toneSignal;

    writeIndex = endSample + 1;

    if keyIndex < numKeys

        writeIndex = ...
            writeIndex + numPauseSamples;

    end

end

%% Time-Domain Visualisation

sequenceTime = ...
    (0:length(dtmfSignal)-1) / Fs;

figure;

plot(sequenceTime, dtmfSignal);

xlabel("Time (s)");
ylabel("Amplitude");
title("Multi-Key DTMF Signal");
grid on;

%% Audio Playback

sound(dtmfSignal, Fs);

%% ------------------------- AUTOMATIC SEGMENTATION -------------------------

%% Calculate Short-Time Energy

signalPower = dtmfSignal .^ 2;

energyWindowSeconds = 0.02;

energyWindowSamples = ...
    round(energyWindowSeconds * Fs);

shortTimeEnergy = ...
    movmean(signalPower, energyWindowSamples);

%% Plot Short-Time Energy

figure;

plot(sequenceTime, shortTimeEnergy);

xlabel("Time (s)");
ylabel("Short-Time Energy");
title("Short-Time Energy of DTMF Signal");
grid on;

%% Detect Tone Regions

energyThreshold = 0.05;

toneMask = ...
    shortTimeEnergy > energyThreshold;

%% Plot Tone Detection Mask

figure;

plot(sequenceTime, toneMask);

xlabel("Time (s)");
ylabel("Tone Detected");
title("Tone Detection Mask");

ylim([-0.1 1.1]);

grid on;

%% Detect Tone Transitions

toneTransitions = diff(toneMask);

detectedStartSamples = ...
    find(toneTransitions == 1) + 1;

detectedEndSamples = ...
    find(toneTransitions == -1);

%% Handle Signal Boundaries

if toneMask(1)

    detectedStartSamples = ...
        [1, detectedStartSamples];

end

if toneMask(end)

    detectedEndSamples = ...
        [detectedEndSamples, length(toneMask)];

end



%% Merge Segments Separated by Short Gaps
maximumGapSeconds = 0.03;

maximumGapSamples = ...
    round(maximumGapSeconds * Fs);

mergedStartSamples = [];
mergedEndSamples = [];

if ~isempty(detectedStartSamples)
    % retain first segment
    mergedStartSamples = ...
        detectedStartSamples(1);
    
    mergedEndSamples = ...
        detectedEndSamples(1);

    % compare from the second segment
    for segmentIndex = 2:length(detectedStartSamples)
        gapSamples = ...
            detectedStartSamples(segmentIndex) - ...
            mergedEndSamples(end) -1;
        if gapSamples <= maximumGapSamples
            mergedEndSamples(end) = detectedEndSamples(segmentIndex);
        else
            mergedStartSamples = [mergedStartSamples, detectedStartSamples(segmentIndex)];
            mergedEndSamples = [mergedEndSamples, detectedEndSamples(segmentIndex)];
        end
    end
end

detectedStartSamples = mergedStartSamples;
detectedEndSamples = mergedEndSamples;



%% Calculate Detected Segment Durations

segmentLengthsSamples = ...
    detectedEndSamples - ...
    detectedStartSamples + 1;

segmentDurationsSeconds = ...
    segmentLengthsSamples / Fs;

minimumToneDurationSeconds = 0.05;

validSegmentMask = ...
    segmentDurationsSeconds >= minimumToneDurationSeconds;

detectedStartSamples = ...
    detectedStartSamples(validSegmentMask);

detectedEndSamples = ...
    detectedEndSamples(validSegmentMask);

segmentLengthsSamples = ...
    detectedEndSamples - detectedStartSamples + 1;

segmentDurationsSeconds = ...
    segmentLengthsSamples / Fs;



%% Visualise Detected Segment Boundaries

detectedStartTimes = ...
    (detectedStartSamples - 1) / Fs;

detectedEndTimes = ...
    (detectedEndSamples - 1) / Fs;

figure;

plot(sequenceTime, dtmfSignal);

hold on;

for segmentIndex = 1:length(detectedStartTimes)

    xline( ...
        detectedStartTimes(segmentIndex), ...
        "--" ...
    );

    xline( ...
        detectedEndTimes(segmentIndex), ...
        ":" ...
    );

end

xlabel("Time (s)");
ylabel("Amplitude");
title("Automatically Detected DTMF Segments");
grid on;

hold off;

%% ------------------------------- DECODING -------------------------------

%% Prepare Decoding Results

numDetectedSegments = ...
    length(detectedStartSamples);

detectedKeys = ...
    strings(1, numDetectedSegments);

detectedLowFrequenciesHz = ...
    zeros(1, numDetectedSegments);

detectedHighFrequenciesHz = ...
    zeros(1, numDetectedSegments);

%% Decode Each Automatically Detected Segment

for keyIndex = 1:numDetectedSegments

    %% Extract Current Segment

    startSample = ...
        detectedStartSamples(keyIndex);

    endSample = ...
        detectedEndSamples(keyIndex);

    toneSegment = ...
        dtmfSignal(startSample:endSample);

    %% Prepare Frequency-Domain Analysis

    N = length(toneSegment);

    halfN = floor(N/2) + 1;

    frequencyAxis = ...
        (0:halfN-1) * Fs / N;

    %% Frequency-Domain Analysis

    signalFFT = fft(toneSegment);

    magnitudeSpectrum = ...
        abs(signalFFT) / N;

    singleSidedSpectrum = ...
        magnitudeSpectrum(1:halfN);

    singleSidedSpectrum(2:end-1) = ...
        2 * singleSidedSpectrum(2:end-1);

    %% Find Low DTMF Frequency Bins

    lowFrequencyIndices = ...
        zeros(size(lowFrequenciesHz));

    for i = 1:length(lowFrequenciesHz)

        targetFrequencyHz = ...
            lowFrequenciesHz(i);

        [~, closestIndex] = min( ...
            abs(frequencyAxis - targetFrequencyHz) ...
        );

        lowFrequencyIndices(i) = ...
            closestIndex;

    end

    %% Find High DTMF Frequency Bins

    highFrequencyIndices = ...
        zeros(size(highFrequenciesHz));

    for i = 1:length(highFrequenciesHz)

        targetFrequencyHz = ...
            highFrequenciesHz(i);

        [~, closestIndex] = min( ...
            abs(frequencyAxis - targetFrequencyHz) ...
        );

        highFrequencyIndices(i) = ...
            closestIndex;

    end

    %% Detect Low DTMF Frequency

    lowFrequencyAmplitudes = ...
        singleSidedSpectrum(lowFrequencyIndices);

    [detectedLowAmplitude, detectedLowIndex] = ...
        max(lowFrequencyAmplitudes);

    detectedLowFrequencyHz = ...
        lowFrequenciesHz(detectedLowIndex);

    %% Detect High DTMF Frequency

    highFrequencyAmplitudes = ...
        singleSidedSpectrum(highFrequencyIndices);

    [detectedHighAmplitude, detectedHighIndex] = ...
        max(highFrequencyAmplitudes);

    detectedHighFrequencyHz = ...
        highFrequenciesHz(detectedHighIndex);

    %% Decode DTMF Key

    detectedKey = keypad( ...
        detectedLowIndex, ...
        detectedHighIndex ...
    );

    detectedKeys(keyIndex) = ...
        detectedKey;

    detectedLowFrequenciesHz(keyIndex) = ...
        detectedLowFrequencyHz;

    detectedHighFrequenciesHz(keyIndex) = ...
        detectedHighFrequencyHz;

end

%% Combine Sequences

decodedSequence = ...
    join(detectedKeys, "");

selectedSequence = ...
    join(selectedKeys, "");

%% Display Decoding Results

fprintf("\n");

fprintf( ...
    "Selected sequence: %s\n", ...
    selectedSequence ...
);

fprintf( ...
    "Decoded sequence:  %s\n", ...
    decodedSequence ...
);

fprintf("\n");

for keyIndex = 1:numDetectedSegments

    fprintf( ...
        "Segment %d: %s -> %.0f Hz + %.0f Hz\n", ...
        keyIndex, ...
        detectedKeys(keyIndex), ...
        detectedLowFrequenciesHz(keyIndex), ...
        detectedHighFrequenciesHz(keyIndex) ...
    );

end

%% Validate Decoding

if ...
        numDetectedSegments == numKeys && ...
        all(detectedKeys == selectedKeys)

    fprintf( ...
        "Result: all keys decoded correctly.\n" ...
    );

else

    fprintf( ...
        "Result: decoding error detected.\n" ...
    );

end

%% Plot Frequency Spectrum of Final Detected Segment

if numDetectedSegments > 0

    figure;

    plot( ...
        frequencyAxis, ...
        singleSidedSpectrum ...
    );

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

    xlim([0 2000]);

    grid on;

    hold off;

end
