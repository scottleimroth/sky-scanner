# Biofeedback / neurofeedback: EEG → ceiling art

## The concept

Use a home-built EEG sensor to read your brain's electrical activity live,
then project it as colour, shape, and motion on the ceiling via the existing
sky-scanner projector pipeline.

This is **separate hardware from the RTL-SDR**. The SDR stays RF-only;
a Pi Pico (or Pi 5's own GPIO) reads the EEG front-end and drives the display.

---

## EEG signal basics

| Parameter | Value |
|-----------|-------|
| Voltage range | 1–100 µV RMS |
| Bandwidth | ~0.5 Hz – 100 Hz |
| Typical lead impedance | 1–10 kΩ (wet) / 50–500 kΩ (dry) |

The signal is tiny and极易 contaminated by:
- Muscle (blink, jaw clench, neck)
- Mains hum (50 Hz AU, with harmonics)
- Electrode motion artefact (< 0.5 s settling time for wet)

**Contactless EEG is not practically possible at consumer/hobbyist scale.**
Radar and optical methods (fNIRS, mmWave) measure blood flow or gross head motion, not the µV postsynaptic potentials that are EEG. If you want actual brain rhythms, you need scalp contact.

---

## Home-build options ranked by effort / quality

### 1. Crude but functional: dry electrode + instrumentation amp
**Cost**: ~$40–60  
**Parts**:
- TI INA128 or AD620 instrumentation amplifier (gain 50–1000)
- Two or four gold-plated PCB-mounted "spikes" or washers as electrodes
- Pi Pico or Arduino Nano (ADC)
- 3.5 mm audio cable or shielded wire

**Build**:
- Each electrode = INA128 non-inverting input, reference electrode to ground
- Pi Pico ADC reads amplified voltage at 250–500 Hz
- Skin prep optional (alcohol wipe) for better contact

**Quality**: usable for alpha-wave presence/absence (8–13 Hz). Resolution ~5–10 µV after gain.

### 2. Proper 2-channel EEG: AFE4490 or ADS1299 breakout
**Cost**: ~$80–150  
**Parts**:
- TI ADS1299 8-channel EEG AFE (breakout board from AliExpress / LCSC / Adafruit clone)
- Or TI AFE4490 (PPG/ECG focused, but can do 1–2 channel EEG with external electrodes)
- Dry Ag/AgCl electrodes or conductive polymer pads
- Pi Pico W or ESP32-S3 (SPI host)

**Quality**: 24-bit @ 250–500 SPS. Good enough for alpha/beta band-power classification, simple SSVEP, and meditation-entrainment demos. Comparable to consumer headbands ( Muse, OpenBCI Ganglion).

### 3. Reference design: OpenBCI Cyton / Gangion clone
**Cost**: ~$200–400 if you source chips yourself  
**Parts**:
- ADS1299 + XMEGA microcontroller + WiFi/BLE module
- Open-source firmware available

---

## Electrode placement for visual feedback

For a single-person biofeedback ceiling display you don't need 10–20 electrodes.
Two or four is enough:

- **Fp1 / Fp2** (frontal, above the eyebrows) — alpha waves strongest here when eyes closed; beta when eyes open / concentrating
- **Reference**: behind the ear (lobe) or linked mastoids
- **Ground**: Fpz or forehead centre

Simplest non-invasive mount: 
- Two 10 mm gold discs on a 3D-printed headband
- Conductive gel or TEN20 paste for wet (better contact)
- Or dry "spring-loaded" pogo pins on a headband

---

## Signal chain to ceiling

```
[Scalp electrodes]
    → [EEG front-end (INA128 / ADS1299)]
        → [Pi Pico W SPI @ 250 Hz]
            → [USB serial or BLE → Pi 5]
                → [Python process: band-power + state classifier]
                    → [HTTP/WebSocket → Chromium kiosk on ceiling]
```

The sky-scanner's existing Chromium kiosk at `localhost:8080` can serve a new
`/neuro/` page — same projector, just a different visualisation.

### On the Pi 5
A lightweight FastAPI / Flask endpoint:
- Accepts `{alpha_power, beta_power, theta_power, blink_rate}` via BLE or serial
- Serves a canvas animation:
  - **Alpha dominant** (relaxed, eyes closed) → slow-moving, deep blue / indigo, large soft blobs
  - **Beta dominant** (focused, stressed) → fast-moving, amber / red, sharp edges
  - **High theta** (meditative, drowsy) → green / teal, flowing sine waves
  - **Blink artefact** → momentary white flash / ripple
  - **No signal / electrode pop** → red static / "SIGNAL LOST" warning

This is the actual integration point with the sky-scanner repo. The SDR IR
the RF sensor; the EEG biofeedback runs as a second service on the same Pi.

---

## Privacy note

EEG data is biometric. If you log it:
- Store locally only (no cloud sync by default)
- If sharing visual captures, strip timestamps that could cross-reference with other identifying data
- AU privacy law (Privacy Act 1988) considers health data "sensitive information"

---

## What you cannot do (be honest)

- **Contactless brain waves**: not with hobbyist gear. No exceptions.
- **Read specific thoughts / images from EEG**: impossible with current consumer tech.
- **Diagnose epilepsy / seizures**: consumer EEG will miss clinically relevant events; don't use for medical triage.
- **EEG over WiFi alone**: WiFi radar can detect gross head motion, but not rhythms. The dipole breathing sensor described earlier is the closest "no-contact" proxy, and it's measuring chest motion, not brain.

---

## Recommendation

Build the **INA128 + Pi Pico dry-electrode rig first** (~$50, one afternoon).
Validate alpha-modulation (eyes open vs eyes closed) before committing to a
ADS1299. If the raw signal looks clean, the ADS1299 is a drop-in upgrade.

I'll add this as `science-modes/bio-feedback/README.md` with a parts list,
schematic, and the Pi-side Python process skeleton.
