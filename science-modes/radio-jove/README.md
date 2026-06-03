# Radio JOVE mode

Detect and timestamp Jupiter decametric (S-burst / L-burst) radio emissions.
Builds a long-term dataset correlating Io-phase, Jupiter rotation, and solar wind.

## What you need
- RTL-SDR Blog V4 (HF upconverter required)
- Random wire antenna: 10–15 m horizontal, 3–5 m high, fed with L-match
- HF preamp active at the feedpoint (<2 dB NF; e.g. SPF-5121 or homebrew J310)
- Bandpass filter 18–28 MHz to reject broadcast band overload

## Freq range
- S-bursts: 18–24 MHz, narrowband (sub-kHz), fast drift
- L-bursts: 24–30 MHz, broader (~50 kHz), slower drift

## How it separates signals
- Jupiter's true S-bursts have a positive or negative drift of ~5–50 MHz/s,
  concentrated around 0.05 Hz bandwidth — very narrow and very fast.
- Most man-made interference is either static (FM broadcast bleed) or wider (comms).
- The discriminator is **drift rate + bandwidth + repetition pattern**; not just frequency.
- A matched filter tuned to S-burst envelopes triggers detection; pulses clustered
  at Io-phase recurring intervals are reported as "storm events".

## Processing pipeline
`scripts/radio-jolve.py`:
1. `rtl_sdr -f 18000000 -s 256000 - |` → raw IQ at 18 MHz centre
2. Channel filter to 18–24 MHz, decimate to 2 kHz output
3. Spectrogram with 10 ms FFT, 50% overlap
4. Burst trigger: power > 6 dB above rolling 30-second baseline
5. Drift-rate classifier:
   - S-burst: |drift| > 1 MHz/s, bw < 5 kHz
   - L-burst: |drift| < 200 kHz/s, bw 20–200 kHz
6. Timestamp + burst count logged to SQLite

## Export
- One row per detection: `{utc_iso, freq_hz, bw_hz, drift_hz_s, burst_type, io_phase, rssi_db}`
- Daily summary: `jove_summary_YYYYMMDD.json` with storm intervals

## Reference
- NASA Radio JOVE Appendix A: https://radiojove.gsfc.nasa.gov
- Queensland University of Technology (QUT) ionosphere group uses similar rigs for southern-hemisphere Jovian storm monitoring.
