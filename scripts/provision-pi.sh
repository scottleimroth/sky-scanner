#!/usr/bin/env bash
set -euo pipefail

# provision-pi.sh
# Headless kiosk setup for sky-scanner
# Run as: sudo bash provision-pi.sh

PI_HOSTNAME="${PI_HOSTNAME:-sky-scanner}"
WIFI_SSID="${WIFI_SSID:-}"
WIFI_PASS="${WIFI_PASS:-}"
STATIC_IP="${STATIC_IP:-}"
GATEWAY="${GATEWAY:-}"

echo "[*] Setting hostname to ${PI_HOSTNAME} ..."
hostnamectl set-hostname "${PI_HOSTNAME}"
sed -i "s/raspberrypi/${PI_HOSTNAME}/g" /etc/hosts

echo "[*] Updating base system ..."
apt-get update
apt-get upgrade -y

echo "[*] Installing dependencies ..."
apt-get install -y --no-install-recommends \
  git python3 python3-pip python3-venv \
  cmake libusb-1.0-0-dev build-essential \
  chromium-browser x11-xserver-utils unclutter \
  network-manager

echo "[*] RTL-SDR driver: blacklisting DVB dongle modules ..."
BLACKLIST="/etc/modprobe.d/blacklist-rtl-sdr.conf"
if [ ! -f "${BLACKLIST}" ]; then
  cat > "${BLACKLIST}" <<'EOF'
blacklist dvb_usb_rtl28xxu
blacklist rtl2832
blacklist rtl2830
EOF
fi

echo "[*] Installing rtl-sdr + dump1090 from source (V4 support) ..."
if [ ! -d /opt/rtl-sdr ]; then
  git clone https://github.com/osmocom/rtl-sdr.git /opt/rtl-sdr
  cd /opt/rtl-sdr
  mkdir -p build && cd build
  cmake .. -DINSTALL_UDEV_RULES=ON
  make -j"$(nproc)"
  make install
  ldconfig
fi

echo "[*] Cloning sky-scanner service repo ..."
mkdir -p /opt/sky-scanner
# If the repo was pre-staged at /tmp/sky-scanner, use it; otherwise clone.
if [ -d /tmp/sky-scanner/.git ]; then
  rsync -a --delete /tmp/sky-scanner/ /opt/sky-scanner/
else
  git clone https://github.com/$(whoami)/sky-scanner.git /opt/sky-scanner 2>/dev/null \
    || git clone https://github.com/USERNAME/sky-scanner.git /opt/sky-scanner
fi

echo "[*] Setting up Python venv ..."
cd /opt/sky-scanner
python3 -m venv .venv
source .venv/bin/activate
pip install --upgrade pip
if [ -f requirements.txt ]; then
  pip install -r requirements.txt
fi
deactivate

echo "[*] Kiosk / Xorg setup ..."
# Automatically start X on boot for the 'pi' user.
cat > /etc/systemd/system/xorg-kiosk.service <<'EOF'
[Unit]
Description=Xorg kiosk session
After=multi-user.target
[Service]
User=pi
Group=pi
Environment=DISPLAY=:0
Environment=XAUTHORITY=/home/pi/.Xauthority
ExecStart=/usr/bin/startx
Restart=on-failure
[Install]
WantedBy=multi-user.target
EOF

# Chromium autostart for the visualiser.
mkdir -p /home/pi/.config/lxsession/LXDE-pi
cat > /home/pi/.config/lxsession/LXDE-pi/autostart <<'EOF'
@xset s off
@xset -dpms
@xset s noblank
@chromium-browser --noerrdialogs --kiosk --incognito http://localhost:8080
EOF
chown -R pi:pi /home/pi/.config

echo "[*] Enabling services ..."
systemctl daemon-reload
systemctl enable xorg-kiosk.service
systemctl enable sky-scanner.service || true

echo "[*] GPU memory: setting 256 MB for display ..."
# Add gpu_mem=256 to /boot/config.txt if not already set.
grep -q '^gpu_mem=' /boot/config.txt || echo 'gpu_mem=256' >> /boot/config.txt

echo "[*] Edit /etc/systemd/system/sky-scanner.service if you need a static IP."
echo "[✓] Provision complete. Reboot to apply."
