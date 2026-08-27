function [dtmfSignal, sequenceTime] = generateDtmfSequence( ...
    selectedKeys, ...
    Fs, ...
    toneDurationSeconds, ...
    pauseDurationSeconds ...
)

    %% DTMF Definitions

    [lowFrequenciesHz, highFrequenciesHz, keypad] = ...
        getDtmfDefinitions();

    %% Sampling Parameters

    numToneSamples = ...
        round(toneDurationSeconds * Fs);

    numPauseSamples = ...
        round(pauseDurationSeconds * Fs);

    toneTime = ...
        (0:numToneSamples-1) / Fs;

    %% Prepare Multi-Key Signal

    numKeys = length(selectedKeys);

    numSignalSamples = ...
        numKeys * numToneSamples + ...
        (numKeys - 1) * numPauseSamples;

    dtmfSignal = ...
        zeros(1, numSignalSamples);

    writeIndex = 1;

    %% Generate Multi-Key Signal

    for keyIndex = 1:numKeys

        currentKey = ...
            selectedKeys(keyIndex);

        [row, column] = ...
            find(keypad == currentKey);

        lowFrequencyHz = ...
            lowFrequenciesHz(row);

        highFrequencyHz = ...
            highFrequenciesHz(column);

        lowTone = ...
            sin(2*pi*lowFrequencyHz*toneTime);

        highTone = ...
            sin(2*pi*highFrequencyHz*toneTime);

        toneSignal = ...
            lowTone + highTone;

        % Normalise the tone to the range [-1, 1].
        toneSignal = ...
            toneSignal / max(abs(toneSignal));

        startSample = ...
            writeIndex;

        endSample = ...
            startSample + numToneSamples - 1;

        dtmfSignal(startSample:endSample) = ...
            toneSignal;

        writeIndex = ...
            endSample + 1;

        if keyIndex < numKeys

            writeIndex = ...
                writeIndex + numPauseSamples;

        end

    end

    %% Create Time Axis

    sequenceTime = ...
        (0:length(dtmfSignal)-1) / Fs;

end