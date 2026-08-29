# MATLAB DTMF Decoder

A MATLAB digital signal processing project for generating, recording, segmenting, and decoding Dual-Tone Multi-Frequency (DTMF) signals.

## Features

- Standard 16-key DTMF keypad and frequency definitions
- Single-key and multi-key DTMF signal generation
- Microphone audio recording for real DTMF input
- Generated and microphone input modes
- Time-domain signal visualisation
- Short-time energy calculation
- Adaptive noise-aware tone segmentation
- Automatic tone and silence detection
- Short-gap merging and minimum-duration filtering
- FFT-based frequency-domain analysis
- Detection of standard low- and high-frequency DTMF components
- Automatic DTMF key decoding
- Multi-key sequence decoding
- Segment-boundary and frequency-spectrum visualisation
- Controlled additive white Gaussian noise (AWGN) simulation
- Reproducible Monte Carlo noise-robustness evaluation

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

Microphone decoding has also been tested using:

- virtual DTMF dial-pad audio
- physical phone dial tones played into the computer microphone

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