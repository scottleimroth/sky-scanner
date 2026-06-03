#!/usr/bin/env bash
# pager-decode.sh — pipe RTL-SDR IQ into multimon-ng for POCSAG decode.
# Assumes multimon-ng is installed from source: 
#   git clone https://github.com/EliasOenal/multimon-ng && cd multimon-ng && mkdir build && cd build && cmake .. && make
# Usage: bash pager-decode.sh [freq_hz]

FREQ="${1:-152000000}"   # Default: common AU public-safety pager band
SAMPLE_RATE=48000
GAIN=40

rtl_sdr -f "$FREQ" -s "$SAMPLE_RATE" -g "$GAIN" - \
  | multimon-ng -t raw -a POCSAG512 -a POCSAG1200 -a POCSAG2400 -
