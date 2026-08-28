# MATLAB DTMF Decoder

A MATLAB digital signal processing project for generating, recording, segmenting, and decoding Dual-Tone Multi-Frequency (DTMF) signals.

## Current Features

- Standard DTMF keypad and frequency definitions
- Single-key and multi-key DTMF signal generation
- Microphone audio recording for real DTMF input
- Generated and microphone input modes
- Time-domain signal visualisation
- Short-time energy calculation
- Adaptive energy thresholding for tone detection
- Automatic tone and silence segmentation
- Short-gap merging and minimum-duration filtering
- FFT-based frequency-domain analysis
- Detection of standard low- and high-frequency DTMF components
- Automatic DTMF key decoding
- Multi-key DTMF sequence decoding
- Segment boundary and frequency-spectrum visualisation
- Validation of generated DTMF sequences

## Current Status

The decoder supports end-to-end decoding from both generated MATLAB signals and microphone recordings.

Microphone decoding has been tested using:

- virtual DTMF dial-pad audio
- physical phone dial tones played into the computer microphone

## Planned

- Improve robustness under background noise
- Improve frequency detection robustness
- Test decoding across different recording levels and environments