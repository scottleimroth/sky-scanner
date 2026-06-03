# Meteor scatter mode

Detect and count meteors by listening for brief reflections of distant FM broadcast carriers off ionised meteor trails at ~90 km altitude.

## What you need
- RTL-SDR Blog V4
- Dipole pointed at the strongest FM transmitter within ~300 km
- Optional: narrow bandpass filter centred on that transmitter (to suppress adjacent channel FM bleed)

## Freq range
- 88.0–108.0 MHz (broadcast FM)
- Best target: nearest high-power (100 kW+) station — e.g. triple j at 105.5 MHz

## Signal separation: how meteors stand out
- Multiple FM carriers can be in range simultaneously, each producing its own reflections.
- Each station gets its own detection channel — the script FFT-peaks around each carrier independently.
- **Underdense trails** (most common): short 0.1–2 second reflections with fast rise/exponential decay.
- **Overdense trails** (bright fireballs): longer, can last 5–10 seconds, with flat top.
- The classifier uses:
  1. Rise time (< 100 ms = meteor; thermal noise is slow)
  2. Duration band (0.1–2 s = underdense, 2–10 s = overdense)
  3. Amplitude shape (exponential decay = meteor; flat = aircraft)
- Simultaneous reflections from the same meteor appear on multiple FM channels at once — correlated detections become a "multi-station confirm" with higher confidence.

## Processing pipeline
`scripts/meteor-scatter.py`:
1. FFT sweep 88–108 MHz, 2 kHz bins, 200 ms integration
2. Track amplitude per carrier bin
3. Per-channel trigger: delta > threshold over rolling noise floor
4. Shape classifier:
   - underdense: rise < 100ms, duration 0.1–2 s, decay exponential
   - overdense: duration 2–10 s, sustained amplitude
5. Multi-station correlation: if two or more carriers spike within 0.5 s, flag as "confirmed"
6. Output: `{utc_iso, freq_hz, carrier, type, duration_s, amplitude_db, azimuth_est}`

## Export
- Daily CSV: `meteor_YYYYMMDD.csv` — columns match IMO VMDB requirements
- Summary JSON: `{date, total, underdense, overdense, multi_confirm,最强_carrier}`
- Optional MQTT topic `sky-scanner/meteor/count` for dashboard fan-out

## Notes
- Peak periods: Orionids (Oct), Eta Aquariids (May), Southern Taurids (Nov), Perseids (Aug)
- Lunar phase matters — new moon nights see higher reports because background noise is lower
- Southern Hemisphere showers (Eta Aquariids, Orionids) are better from AU than from Europe/US — you're filling a real sampling gap.
