# ☢️ sky-scanner

**Ceiling-mounted RTL-SDR + Raspberry Pi EM spectrum visualizer.**
Radio waves made visible: a full-sky colour map of local emissions, projected onto your ceiling.

---

## What it is

A Raspberry Pi 5 polls the local RF environment via an RTL-SDR Blog V4 dongle, computes an event-related spectral / waterfall display, and drives a ceiling-mounted projector with a full-hemisphere visualisation. Think of it as a real-time radio aurora: FM broadcast towers, WiFi channels, ADS-B aircraft, LoRa / ISM bands — all mapped to colour and brightness.

The design is:
- **RX only** — no transmit.
- **Headless** — runs as a systemd service, kiosk-mode output over HDMI.
- **DIY, not fab** — off-the-shelf parts, no custom board required beyond cables and a mount.

---

## Bill of Materials (AU, June 2026)

Prices are current live prices / indicative AU retail (incl. GST where checked).
Stock status changes daily — check before ordering.

| Part | Who | Estimated AUD | Link |
|------|-----|---------------|-------|
| Raspberry Pi 5 8GB | Core Electronics (NSW) | ~$286 inc GST | <https://www.core-electronics.com.au/raspberry-pi-5-model-b-8gb.html> |
| RTL-SDR Blog V4 + dipole kit | eBay AU (AU stock) | ~$95–120 | <https://www.ebay.com.au/itm/276000581691> (AU listing; search "RTL-SDR Blog V4 Australia" for alternatives — Amazon AU showing "currently unavailable") |
| 30 mm Pi active cooler | Core Electronics | ~$9 | <https://www.core-electronics.com.au/official-raspberry-pi-5-active-cooler.html> |
| Official Raspberry Pi USB-C 27W PSU | Core Electronics | ~$21 inc GST | <https://www.core-electronics.com.au/official-raspberry-pi-white-usb-c-power-supply-5-1v-27w.html> |
| Official Raspberry Pi 5 case (red/white, optional) | Core Electronics | ~$17 | <https://www.core-electronics.com.au/official-raspberry-pi-5-case.html> |
| micro-HDMI → HDMI 1 m cable | Core Electronics | ~$7 | <https://www.core-electronics.com.au/micro-hdmi-to-standard-hdmi-cable.html> |
| Native 1080p LED projector (upward throw) | Kogan (budget) or Amazon AU | ~$100–160 | <https://www.kogan.com/au/c/tv-home-theatre-and-audio/home-entertainment-3762/projectors/> — filter for native 1080p; e.g. ALLIUMS / YOPOWER budget range |
| Ceiling/head rotator mount 1/4-20 | Bunnings / Amazon AU / eBay AU | ~$20–40 | Search "projector ceiling mount 1/4-20"; Bunnings photography/lighting section; <https://www.amazon.com.au/s?k=projector+ceiling+mount>
| Safety tether / steel cable | Bunnings | ~$5–10 | Light-duty steel swag + clip |
| 16 GB+ microSD (A2, for Pi OS) | Core Electronics / Amazon AU | ~$15–25 | Any A2/UHS-I class 10 |
| Misc: tape, zip ties, ethernet cable | Already own | ~$0–10 | — |

**Totals**
- **Bare-bones** (no case, projector sourced): ~$480–540 AUD.
- **Comfortable** (case + better projector + mount): ~$560–620 AUD.

---

## Where to buy in AU

| Store | Best for |
|-------|----------|
| Core Electronics (Newcastle, NSW) | Pi 5, accessories; ships AusPost same-day dispatch |
| Amazon AU | Mega-budget projectors, cables, mounts |
| Kogan | Budget projectors; watch "native 1080p" — many listings are "supports 1080p" (scaled) |
| eBay AU | RTL-SDR Blog V4 when AU stock exists; ceiling mounts |
| Bunnings | Ceiling-hardware, steel cable, clips |
| RF Design / Modtronix | Alternative SDR sources if eBay dries up |

---

## Server / software provisioning

The repo includes a `scripts/` directory with:
- Pi OS provisioning script (network, user, kiosk mode, systemd service)
- Headless HDMI / kiosk setup
- `sky-scanner` service unit + config template

To use them:

```bash
# On the Pi
sudo raspi-config   # enable SSH, set hostname, set GPU mem
git clone <this-repo>
cd sky-scanner
bash scripts/provision-pi.sh
sudo cp systemd/sky-scanner.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now sky-scanner
```

---

## Hardware considerations

- **Projector lumen requirement**: ceiling bounce loses most of the brightness. 200 ANSI / 300 LED lumen is the realistic floor in a dim room; 500+ ANSI makes it pop.
- **"Native 1080p" vs "1080p supported"**: native = actual 1920×1080 panels; supported = upscaled from 720p/480p. Buy native.
- **USB-C power**: Pi 5 needs 5.1V 27W USB-PD. Cheap AU bundles often ship 5V 3A bricks that brown-out under load.
- **micro-HDMI not mini-HDMI**: Pi 5 uses micro-HDMI. Confirm cable type.
- **Ceiling mount geometry**: the projector needs to point upward. A swivel bracket (1/4-20 standard tripod thread) gives tilt/rotate; add a safety tether so a mount failure ends with the unit dangling, not free-falling.
- **Antenna position**: dipole should hang clear of Pi metalwork (you’re mounting to a ceiling). SMA-mount extension + flexible arm works; keep it away from the USB/Ethernet EMI sources.

---

## Current blockers / live checks

- RTL-SDR Blog V4 is **out of stock on Amazon AU** as of this BOM. Use the linked eBay AU listing, or substitute an RTL-SDR Blog V3 if V4 lead times are long (V3 works fine for this build; V4 only matters if you want the HF upconverter & sharper TCXO).
- projecting onto a white ceiling works OK in a dark room. For a dedicated surface, consider a circular ceiling disc/lamination (white or lightly tinted) mounted higher than the light fixture.

---

Maintained by hugin / Hermes agent. Open an issue with supplier price updates so this BOM stays current.
