# Speech-Analysis-Multirate-Processing-and-Image-Compression
Applying DSP to 1-D and 2-D signals in MATLAB

# Speech Analysis, Multirate Processing, and Image Compression in MATLAB

A modular Digital Signal Processing (DSP) suite implementing 1-D speech feature extraction, narrow-band interference filtering, multirate sample-rate conversion, and 2-D block-DCT image compression using MATLAB's Signal Processing and Image Processing Toolboxes.

## 1. Overview

This repository demonstrates practical DSP workflows across 1-D acoustic signals and 2-D grayscale imagery using built-in reference datasets (`mtlb` and `cameraman.tif`) for zero-dependency execution:

- **Speech Analysis and Filtering (`speech_analysis.m`):** Segments non-stationary speech into overlapping 30 ms frames to extract short-time energy, zero-crossing rate (ZCR), fundamental pitch frequency, and Short-Time Fourier Transform (STFT) spectrograms, followed by narrow-band interference suppression via a digital band-stop FIR filter.
- **Multirate Signal Processing (`multirate_processing.m`):** Evaluates sample-rate conversion across downsampling, anti-aliased decimation, zero-inserted interpolation, and polyphase rational resampling (3/2), quantifying spectral aliasing and band-limited reconstruction fidelity.
- **Block-DCT Image Compression (`image_compression.m`):** Implements JPEG-style 8x8 Discrete Cosine Transform (DCT) energy compaction, analyzing rate-distortion trade-offs across varying spectral truncation thresholds using Peak Signal-to-Noise Ratio (PSNR) and Structural Similarity Index (SSIM).

## 2. Repository Architecture

Each module follows a self-contained Input -> Processing -> Measurement pipeline coordinated by `main.m`:

| File | Responsibility | Core Toolbox Functions |
| :--- | :--- | :--- |
| `main.m` | Entry-point script that initializes the workspace and executes all three modules sequentially. | `clc`, `close all` |
| `speech_analysis.m` | Frames `mtlb` speech, computes time-domain features and pitch, plots the spectrogram, injects a 3 kHz tone, and applies band-stop filtering. | `buffer`, `xcorr`, `spectrogram`, `hamming`, `bandstop`, `snr` |
| `multirate_processing.m` | Performs downsampling, decimation, interpolation, and 3/2 rational resampling, plotting Welch power spectral densities for comparison. | `downsample`, `decimate`, `interp`, `resample`, `pwelch`, `snr` |
| `image_compression.m` | Applies forward and inverse 8x8 block DCT across four compression levels and plots rate-distortion curves. | `im2double`, `dctmtx`, `blockproc`, `psnr`, `ssim` |

![Block diagram of the three modules](images/block_diagram.png)

*Block diagram: input, processing and output of each module.*

## 3. Prerequisites and Quick Start

### System Requirements

- **MATLAB:** Release R2019b or newer (compatible with MATLAB Online)
- **Toolboxes:** Signal Processing Toolbox, Image Processing Toolbox

### Execution

1. Clone or place all four `.m` files in the same working directory.
2. Set that directory as MATLAB's Current Folder.
3. Execute `main` in the Command Window:

```matlab
>> main
```

4. Quantitative metrics (pitch, SNR, and reconstruction SNR) print directly to the Command Window alongside four diagnostic figure windows. Individual modules can also be invoked standalone (`speech_analysis`, `multirate_processing`, or `image_compression`).

## 4. Technical Methodology

### 4.1 1-D Speech Analysis and Interference Filtering (`speech_analysis.m`)

Because vocal tract configurations evolve continuously, the normalized speech signal (`Fs = 7418 Hz`) is partitioned into overlapping 30 ms frames (`N = round(0.030 * Fs)`) with a 10 ms hop (`H = round(0.010 * Fs)`) using `buffer`, ensuring quasi-stationarity within each analysis window.

- **Short-Time Energy:** Quantifies frame-level signal intensity (`E_m = sum(x_m[n]^2)`), peaking during high-amplitude voiced phonemes (vowels) and dropping near zero during inter-syllable pauses.
- **Zero-Crossing Rate (ZCR):** Measures the rate of sign changes per frame (`Z_m = sum(|sgn(x_m[n]) - sgn(x_m[n-1])|) / (2 * N)`), elevated in broadband unvoiced fricatives (s, sh, f) as well as high-harmonic voiced segments.
- **Autocorrelation Pitch Tracking:** Estimates fundamental vocal-cord frequency (`F0 = Fs / k_peak`) within 60-400 Hz on the peak-energy frame. To prevent vocal-tract resonances (formants) from introducing false secondary correlation peaks, centre-clipping (zeroing samples below 30% of the frame peak) isolates the underlying pitch periodicity.
- **STFT Spectrogram and Band-Stop Filtering:** A 512-point FFT with a Hamming window renders the time-frequency spectrogram. To evaluate narrow-band noise rejection, a 3 kHz sinusoidal interference tone (`0.3 * sin(2 * pi * 3000 * t)`) is injected and suppressed using a digital band-stop filter spanning 2.8-3.2 kHz.

### 4.2 1-D Multirate Signal Processing (`multirate_processing.m`)

Evaluates sampling-rate conversion by integer factor `M = 2` and rational factor `L / M = 3 / 2`:

- **Naive Downsampling (`downsample`):** Retains every M-th sample without low-pass filtering. Reducing the Nyquist limit to `Fs / (2 * M)` causes spectral energy above 1854.5 Hz to fold back into the baseband as aliasing distortion.
- **Anti-Aliased Decimation (`decimate`):** Precedes downsampling with a low-pass anti-aliasing filter at cutoff `Fs / (2 * M)`, eliminating fold-over distortion at the cost of permanently discarding upper-band spectral content.
- **Zero-Inserted Interpolation (`interp`):** Upsamples the decimated signal by `L = 2` and applies a low-pass interpolation filter to attenuate periodic imaging spectra and restore the original 7418 Hz rate.
- **Polyphase Rational Resampling (`resample`):** Converts the rate by 3/2 (11127 Hz) using a unified polyphase FIR filter structure, preserving the original speech bandwidth without distortion.

### 4.3 2-D Block-DCT Image Compression (`image_compression.m`)

Exploiting high spatial correlation between adjacent pixels, `cameraman.tif` (256x256) is segmented into non-overlapping 8x8 blocks `B` and transformed into the frequency domain using the orthonormal DCT matrix `T = dctmtx(8)`:

```matlab
C = T * B * T';
B_hat = T' * (C .* Mask) * T;
```

Because signal energy concentrates in the low-frequency upper-left coefficients, high-frequency components are discarded via triangular diagonal masks (`u + v < m` for `m` in `{6, 4, 3, 2}`), retaining `K` in `{21, 10, 6, 3}` coefficients out of 64 per block prior to inverse reconstruction.

- **Compression Ratio (CR):** `CR = 64 / K` (measured by retained transform coefficients per 8x8 block).
- **Peak Signal-to-Noise Ratio (PSNR):** `PSNR = 10 * log10(MAX^2 / MSE) dB`.
- **Structural Similarity Index (SSIM):** Quantifies perceptual fidelity across luminance, contrast, and structural correlation (`1.0` denotes an identical reconstruction).

## 5. Experimental Benchmarks and Analysis

### 5.1 Speech Analysis and Filtering

| Parameter or Metric | Measured Value | Technical Notes |
| :--- | :--- | :--- |
| Estimated Pitch (F0) | 239 Hz | Matches expected range for adult female speech (150-250 Hz). |
| Spectrogram Harmonic Spacing | ~240 Hz | Frequency-domain harmonic bands corroborate the time-domain pitch estimate. |
| Corrupted Signal SNR (+3 kHz tone) | 0.1 dB | High-amplitude narrow-band interference severely degrades SNR. |
| Filtered Signal SNR (2.8-3.2 kHz stopband) | 26.8 dB | +26.7 dB SNR improvement; residual speech harmonics near 3.1 kHz cap the upper bound. |

![Speech waveform, energy, zero-crossing rate and filtering](images/speech_analysis.png)

*Figure 1: Speech waveform, short-time energy, zero-crossing rate and band-stop filtering.*

Joint Energy-ZCR Interpretation: Short-time energy peaks between 0.10 s and 0.22 s during the primary voiced vowel and drops during the 0.25-0.30 s inter-syllable closure. Because strong pitch harmonics extend up to ~3 kHz during this voiced burst, ZCR also reaches ~0.30, confirming that robust voiced/unvoiced segmentation requires evaluating energy and ZCR jointly.

![Spectrogram of speech](images/spectrogram.png)

*Figure 2: Spectrogram. Evenly spaced bands are pitch harmonics.*

### 5.2 Multirate Spectral Analysis

| Processing Stage | Output Rate | Nyquist Limit | Spectral and Reconstruction Behavior |
| :--- | :--- | :--- | :--- |
| Original Signal | 7418 Hz | 3709 Hz | Baseline speech spectrum spanning 0-3.7 kHz. |
| Downsampled (M = 2, unfiltered) | 3709 Hz | 1854.5 Hz | Spectral floor remains elevated at ~ -40 dB near 1.8 kHz due to fold-over from 1.9-3.7 kHz. |
| Decimated (M = 2, filtered) | 3709 Hz | 1854.5 Hz | Anti-aliasing filter rolls off to ~ -85 dB at the band edge, suppressing ~40 dB of aliased energy. |
| Interpolated Back (L = 2) | 7418 Hz | 3709 Hz | Yields 9.3 dB reconstruction SNR; content above 1854.5 Hz is unrecoverable post-decimation, with a minor filter image (~ -63 dB) near 2.2 kHz. |
| Rational Resampled (3/2) | 11127 Hz | 5563.5 Hz | Preserves the 0-3.7 kHz speech band intact with a flat noise floor (~ -90 dB) above 3.7 kHz. |

![Power spectra of five signals](images/multirate_spectra.png)

*Figure 3: Power spectra of the original, downsampled, decimated, interpolated and resampled signals.*

### 5.3 Image Compression Rate-Distortion Performance

| Cutoff (m) | Coefficients Kept (K / 64) | Compression Ratio (CR) | PSNR (dB) | SSIM | Visual Assessment |
| :---: | :---: | :---: | :---: | :---: | :--- |
| 6 | 21 | 3.0 : 1 | 28.6 dB | 0.91 | Visually lossless; indistinguishable from the reference image. |
| 4 | 10 | 6.4 : 1 | 25.4 dB | 0.83 | Optimal rate-distortion knee; preserves sharp structural edges. |
| 3 | 6 | 10.7 : 1 | 23.8 dB | 0.77 | Noticeable high-frequency smoothing along high-contrast boundaries. |
| 2 | 3 | 21.3 : 1 | 21.9 dB | 0.69 | Prominent 8x8 block-boundary discontinuities typical of low-bitrate JPEG. |

![Original and compressed images with PSNR plot](images/image_compression.png)

*Figure 4: Original image, four compressed images and PSNR vs compression ratio.*

## 6. Validation and Verification Checks

- **Formant Ripple Suppression:** Benchmark testing on a low-pitched voice recording (F0 = 98 Hz) showed that raw autocorrelation locked onto a 333 Hz vocal-tract formant harmonic; adding a 30% centre-clipping threshold eliminated the false peak and restored accurate pitch detection.
- **Cross-Domain Consistency:** Time-domain pitch tracking (239 Hz) was cross-verified directly against frequency-domain harmonic spacing (~240 Hz) in the STFT spectrogram.
- **Spectral Aliasing Quantification:** Comparing Welch PSD estimates (`pwelch`) between `downsample` and `decimate` confirmed the ~40 dB spectral fold-over gap at 1.8 kHz.

## 7. Extending the Codebase

### Custom Audio and Image Inputs

- **Custom Audio:** Replace `load mtlb` in `speech_analysis.m` and `multirate_processing.m` with:

```matlab
[mtlb, Fs] = audioread('input_audio.wav');
mtlb = mtlb(:, 1); % Enforce single-channel mono
```

Ensure filter cutoff and stopband frequencies remain below `Fs / 2`.

- **Audible Inspection:** Use `soundsc(x, Fs)` in the Command Window to audition noisy versus filtered speech, or compare `soundsc(xa, Fs/2)` against `soundsc(xd, Fs/2)` to hear aliasing distortion directly.
- **Custom Images:** Replace `'cameraman.tif'` in `image_compression.m` with any grayscale image (or convert RGB images via `im2gray`) whose dimensions are multiples of 8.

### Future Enhancements

- **Full Baseline JPEG Codec:** Add standard luminance quantization tables, zig-zag coefficient ordering, run-length encoding (RLE), and Huffman entropy coding.
- **Formant and Speaker Feature Extraction:** Integrate Linear Predictive Coding (`lpc`) for vocal-tract formant estimation and Mel-Frequency Cepstral Coefficients (`mfcc`) for speech classification.
- **Real-Time Hardware Target:** Port the FIR band-stop and polyphase resampling filters to an embedded DSP platform (such as TI TMS320C6713) for live audio processing.

## 8. Authors and Acknowledgments

- **Authors:** Nimish Kulkarni, Ankit Gaikwad, Maitreya Chitnis, Soham Thatte, Arnav Patankar
- **Advisor:** Prof. Mahesh Potdar, Department of Electronics and Telecommunication Engineering
