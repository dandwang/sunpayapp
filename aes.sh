#!/usr/bin/env zsh
set -euo pipefail

KEY_STR='J03n4I0okY8cJpdE42tC8oNps2eN08cv'
IV_STR='V3wtaYC3WsE9AoUZ'

KEY_HEX="$(printf '%s' "$KEY_STR" | xxd -p -c 256)"
IV_HEX="$(printf '%s' "$IV_STR" | xxd -p -c 256)"

usage() {
  print -u2 "Usage: ./aes.sh encrypt '<plain_text>' | ./aes.sh decrypt '<base64>'"
  exit 2
}

if [[ $# -ne 2 ]]; then
  usage
fi

mode="${1:l}"
value="$2"

if [[ "$mode" == "encrypt" ]]; then
  python3 - "$value" <<'PY' | openssl enc -aes-256-ctr -K "$KEY_HEX" -iv "$IV_HEX" -base64 -A -nosalt
import sys
data = sys.argv[1].encode("utf-8")
pad_len = 16 - (len(data) % 16)
if pad_len == 0:
    pad_len = 16
sys.stdout.buffer.write(data + bytes([pad_len]) * pad_len)
PY
  printf '\n'
elif [[ "$mode" == "decrypt" ]]; then
  printf '%s' "$value" \
    | openssl enc -d -aes-256-ctr -K "$KEY_HEX" -iv "$IV_HEX" -base64 -A -nosalt \
    | python3 -c 'import sys; data=sys.stdin.buffer.read(); \
        (data and 1) or sys.exit(1); \
        pad_len=data[-1]; \
        (1 <= pad_len <= 16) or sys.exit(1); \
        (data[-pad_len:] == bytes([pad_len]) * pad_len) or sys.exit(1); \
        sys.stdout.write(data[:-pad_len].decode("utf-8"))'
  printf '\n'
else
  usage
fi
