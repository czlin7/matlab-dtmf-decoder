# MATLAB DTMF Decoder

A MATLAB digital signal processing project for generating, recording, segmenting, validating, and decoding Dual-Tone Multi-Frequency (DTMF) signals.

## Features

- Standard 16-key DTMF keypad and frequency definitions
- Single-key and multi-key DTMF signal generation
- Microphone audio recording for real DTMF input
- Generated and microphone input modes
- Time-domain signal visualisation
- Short-time energy calculation
- Noise-aware adaptive tone detection
- Hysteresis-based tone segmentation for improved handling of amplitude decay
- Short-gap merging and minimum-duration filtering
- FFT-based frequency-domain analysis
- Detection of standard low- and high-frequency DTMF components
- Spectral dominance validation for rejecting non-DTMF acoustic events
- Automatic DTMF key decoding
- Multi-key sequence decoding
- Segment-boundary and frequency-spectrum visualisation
- Controlled additive white Gaussian noise (AWGN) simulation
- Reproducible Monte Carlo noise-robustness evaluation

## Detection Pipeline

The decoder processes microphone or generated audio through several stages:

1. Acquire the audio signal.
2. Calculate short-time signal energy.
3. Detect candidate tone regions using adaptive hysteresis thresholds.
4. Merge brief interruptions within candidate regions.
5. Reject candidate segments that are too short.
6. Perform FFT-based spectral analysis on each candidate.
7. Measure the dominant standard DTMF low- and high-frequency components.
8. Reject candidates without sufficiently dominant DTMF frequency components.
9. Decode validated frequency pairs into keypad symbols.

Separating candidate segmentation from spectral validation allows the detector to remain sensitive to weak real-world tones while rejecting many transient noises and other non-DTMF sounds.

## Noise Robustness

The decoder includes a dedicated `evaluateNoiseRobustness.m` benchmark for measuring decoding reliability under controlled Gaussian noise.

The current benchmark uses:

- 8 kHz sampling rate
- full 16-symbol DTMF sequence: `123A456B789C*0#D`
- 0.5 s tone duration
- 0.1 s inter-tone pause
- additive white Gaussian noise
- 1000 Monte Carlo trials per SNR level
- fixed random seed for reproducible results
- 99% successful sequence decoding as the reliability criterion

### Current Result

Under the current synthetic AWGN test configuration, the decoder achieves an empirical 99% reliable SNR limit of:

**-1.00 dB**

Representative full-keypad results:

| SNR | Successful Decodes |
| ---: | ---: |
| 0.00 dB | 100.0% |
| -0.50 dB | 99.9% |
| -1.00 dB | 99.6% |
| -1.25 dB | 98.7% |
| -2.00 dB | 88.3% |
| -3.00 dB | 38.5% |

These results apply specifically to the current synthetic AWGN benchmark configuration and should not be interpreted as a universal real-world performance guarantee.

## Real Audio Testing

Microphone decoding has been tested using:

- virtual DTMF dial-pad audio
- physical phone dial tones played into the computer microphone
- different received signal amplitudes
- naturally decaying phone keypad tones
- non-DTMF transient sounds occurring during recording

The microphone path uses sensitive acoustic segmentation followed by frequency-domain DTMF validation. This allows false-positive acoustic segments to be rejected before constructing the final decoded sequence.

For example, a recording may contain seven detected acoustic candidates while only six satisfy the DTMF spectral criteria and contribute to the decoded sequence.

## Current Limitations

Real microphone decoding is still less reliable when:

- DTMF tones have very short duration
- successive keys have very short spacing
- acoustic conditions significantly distort the received tones

Improving short-duration and closely spaced DTMF recognition is the next robustness stage.

## Project Structure

```text
.
├── main.m
├── evaluateNoiseRobustness.m
└── src/
    ├── decodeDtmfSegments.m
    ├── generateDtmfSequence.m
    ├── getDtmfDefinitions.m
    ├── recordDtmfAudio.m
    └── segmentDtmfSignal.m