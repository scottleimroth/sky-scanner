# Numbers stations and pager decode

Listen-only decoding of shortwave numbers broadcasts and VHF/UHF pager networks.
All content is receive-only; recording/distribution of decoded payload may be
restricted in some jurisdictions. AU law permits reception but check before publishing.

---

## Numbers stations

### What they are
Shortwave broadcast stations that transmit groups of numbers, letters, or tones.
Believed to be one-way encrypted messages from intelligence agencies to undercover agents.
Most use a one-time pad for encryption — without the key, the payload is unbreakable.
Reception is legal; decoding is trivial; publishing content may not be.

### What you'd hear
- A synthetic voice (often female, English or Spanish "phonetic alphabet" style) reading groups of 5 digits
-每隔几组换一种语言的语音，或突然切到数字音调（Morse-like）
- Scheduled at the same UTC time every day, sometimes with a "header" station ID
- Frequencies typically 5–20 MHz, USB, with 10 kW+ transmitters

### How to separate them
- Each station occupies one specific frequency (e.g. "HM01" historically on 17.442 MHz USB). No simultaneous stacking on the same carrier.
- If two stations overlap in time, they will be on different frequencies — your SDR FFT sees them as distinct peaks.
- The script flags each active frequency and logs:
  - Scheduled start/end times
  - Modulation type (USB, AM, CW)
  - Signal strength
  - Audio clip (optional, with timestamp) for later manual transcription

### Decoding
- For **Morse / CW**: `rtl_433` or `morse-decoder` libraries
- For **AM bursts**: record audio with `rtl_sdr` → `sox` → spectrogram; the numbers are in the audio envelope
- For **digital modes** (PSK31, RTTY): `digipan` or `fldigi` auto-detects the protocol

### Output
- `numbers_YYYYMMDD.csv`: `{timestamp, freq_hz, modulation, mode, duration_s, rssi_db}`
- Optional WAV clips in `audio/YYYYMMDD/` for manual inspection

---

## Pager networks (POCSAG)

### What they are
POCSAG (Post Office Code Standardisation Advisory Group) is a 1970s-originated digital paging protocol.
Still in active use in Australia:
- Hospital and aged-care critical alerting (lab results, cardiac alerts, nurse call)
- Fire and emergency services (ESP style call-outs)
- Taxi and courier dispatch networks

### Why they persist
Cellular networks saturate during disasters. Pagers run on dedicated VHF/UHF channels and don't need the public switched network.

### Frequencies (AU)
Common allocations:
- VHF: 148–174 MHz (narrow-band FM simplex)
- UHF: 450–470 MHz (various state/territory licences)
- Some private paging on 27 MHz CB-adjacent channels

### How it separates from everything else
- **Protocol, not just frequency**: POCSAG has a very specific frame structure (576 µs batches, 2-level FSK at 512 / 1200 / 2400 baud). Even on a busy channel, the decoder can pick out valid POCSAG frames from noise by pattern-matching the sync codeword.
- `rtl_433` and `multimon-ng` already contain POCSAG decoders — you just tune and decode.
- Simultaneous pager channels on different frequencies don't conflict: each channel is its own `rtl_sdr` instance.
- One channel often carries many simultaneous pages — POCSAG is broadcast, not addressed in the cellular sense.

### Decoding
```bash
# Pipe SDR IQ into multimon-ng for POCSAG decode:
rtl_sdr -f 152000000 -s 48000 - | multimon-ng -t raw -a POCSAG512 -
```

### Privacy / ethics
- POCSAG payloads are almost always unencrypted. You will see patient names, MRNs, and clinical details.
- This is a real HIPAA / Australian Privacy Principles liability if you log or share raw pages.
- Recommended: log only metadata (timestamp, frequency, channel, message length) unless you have explicit institutional approval.
- Therapeutic Goods Administration (TGA) and state health departments have moved to encrypted paging in some jurisdictions — but roll-out is incomplete.

### Output
- `pager_YYYYMMDD.json`: `{timestamp, freq_hz, baud, ric, message_preview, length, rssi_db}`
- `ric` = Radio Identity Code (the pager address). Map to agency = a second research task.
- Stats: top-10 RICs by frequency = who pages most in your area.

---

## Combined run script
`scripts/multi-decode.sh` runs numbers + pager in parallel on different SDRs or different time slices.
For a single dongle, alternate by time: pager monitor 00:00–06:00 local (emergency overnight), numbers 18:00–22:00 (HF propagation best at dusk).
