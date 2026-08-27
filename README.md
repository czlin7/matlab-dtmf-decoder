# MATLAB DTMF Decoder

A MATLAB digital signal processing project for generating, analysing, segmenting, and decoding Dual-Tone Multi-Frequency (DTMF) signals.

The project is being developed incrementally from synthetic DTMF generation toward decoding signals captured from real audio input.

## Features

### DTMF Signal Generation

* Standard 4×4 DTMF keypad based on ITU-T Recommendation Q.23
* Generation of single-key and multi-key DTMF sequences
* Configurable tone and pause durations
* Normalised audio signal generation
* Audio playback
* Time-domain visualisation

### Frequency Analysis and Decoding

* FFT-based frequency-domain analysis
* Single-sided magnitude spectrum calculation
* Detection of standard DTMF low-frequency components
* Detection of standard DTMF high-frequency components
* Frequency-pair to keypad mapping
* Automatic single-key and multi-key decoding
* Frequency-spectrum visualisation

### Automatic Signal Segmentation

* Short-time energy calculation
* Energy-threshold tone detection
* Automatic tone start and end detection
* Signal-boundary handling
* Short-gap merging for fragmented tone regions
* Minimum-duration filtering for invalid short segments
* Automatic decoding without predefined tone boundaries
* Detected-segment visualisation

### Microphone Input

* Microphone audio recording using MATLAB
* Configurable recording duration
* Explicit audio input device selection
* Conversion of recorded audio into the signal format used by the DSP pipeline
* Recorded waveform visualisation

## Project Structure

```text
matlab-dtmf-decoder/
│
├── main.m
├── README.md
├── .gitignore
│
└── src/
    ├── getDtmfDefinitions.m
    ├── generateDtmfSequence.m
    ├── recordDtmfAudio.m
    ├── segmentDtmfSignal.m
    └── decodeDtmfSegments.m
```

### `main.m`

Configures and coordinates the signal-processing workflow.

### `getDtmfDefinitions.m`

Provides the standard DTMF frequency groups and keypad mapping.

### `generateDtmfSequence.m`

Generates synthetic multi-key DTMF signals.

### `recordDtmfAudio.m`

Records mono audio from a selected computer audio input device.

### `segmentDtmfSignal.m`

Detects DTMF tone regions automatically using short-time energy and segment filtering.

### `decodeDtmfSegments.m`

Performs FFT-based frequency detection and maps detected frequency pairs to DTMF keys.

## Current Pipeline

Synthetic signals currently support the complete decoding workflow:

```text
DTMF key sequence
        ↓
Signal generation
        ↓
Automatic segmentation
        ↓
FFT frequency analysis
        ↓
DTMF frequency detection
        ↓
Key decoding
```

Microphone recording is now available as an additional signal source:

```text
Microphone
    ↓
Audio recording
    ↓
Recorded signal
```

Integration of recorded microphone signals with the full segmentation and decoding pipeline is the next development step.

## Planned

* Decode microphone-recorded DTMF signals
* Adapt segmentation to real recording amplitudes
* Improve threshold selection for real audio
* Noise robustness analysis
* Improved frequency detection under noisy conditions
* Real-time or streaming DTMF decoding
