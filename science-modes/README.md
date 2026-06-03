# science-modes index

Live decode / citizen-science modes for the RTL-SDR V4 + Pi sky-scanner rig.
Each mode has its own folder with a README, processing script, and export spec.

| Mode | Freq range | Primary output | Citizen-science target |
|------|-----------|----------------|------------------------|
| `radio-jove/` | 18–30 MHz | burst counts, drift rate | NASA Radio JOVE |
| `meteor-scatter/` | 88–108 MHz FM carriers | meteor detections CSV | IMO VMDB |
| `solar-bursts/` | 100–1000 MHz | Type II/III burst logs | NOAA SWPC |
| `pager-pocsag/` | VHF/UHF pager bands | decoded pages, alert callbacks | local monitoring |
| `numbers-stations/` | 5–30 MHz shortwave | detected carriers + metadata | local archive |
| `hi-galactic/` | 1420 MHz | spectra, rotation curve | SGPO archive |

---

## Multi-mode schedule

`scripts/multi-mode-scheduler.sh` lets you rotate modes by time-of-day / UTC:
- Daytime hours → solar bursts
- Evening → Jupiter (when visible)
- All night → meteor scatter
- 24/7 low-priority → pager / numbers station monitor

Each mode writes to its own SQLite DB (`/var/lib/sky-scanner/<mode>.db`);
a tiny HTTP server at `http://localhost:8080/science/` exposes current status
and a 24-hour rolling chart.

## Hardware sharing

All modes share the V4+dipole via an L-com / Mini-Circuits power splitter
and simple bandpass filters per mode. Switching between HF, VHF, and UHF
paths is done with either:
- a cheap 3-position relay board (~$15) driven by Pi GPIO, or
- manual SMA patch cables (cheapest for initial deployment).

The scheduler commands the relay to the correct port before starting each
mode's rtl_sdr instance.
