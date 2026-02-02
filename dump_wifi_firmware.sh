#!/usr/bin/env sh
set -eu

OUT_DIR="${1:-}"
if [ -z "$OUT_DIR" ]; then
  echo "Usage: $0 <output-dir>" >&2
  exit 2
fi

command -v adb >/dev/null 2>&1 || {
  echo "adb not found in PATH" >&2
  exit 1
}

mkdir -p "$OUT_DIR"

# Basic sanity info (best-effort)
echo "[i] Device: $(adb shell getprop ro.product.device 2>/dev/null || true)"
echo "[i] Model:  $(adb shell getprop ro.product.model 2>/dev/null || true)"

# Required Wi‑Fi firmware / board data (observed on SM‑T580 gtaxlwifi)
FW_FILES="qwlan30.bin qwlan30_ibss.bin bdwlan30.bin bdwlan32.bin"

# Optional but often useful (observed in /vendor/firmware on this device)
FW_OPTIONAL="utf30.bin utfbd30.bin utfbd32.bin otp30.bin nvm_tlv_tf_1.1.bin rampatch_tlv_tf_1.1.tlv"

WLAN_CFG_FILES="WCNSS_cfg.dat qcom_cfg.ini grippower.info"

# Pull firmware directory (fast) then prune locally.
echo "[i] Pulling /vendor/firmware ..."
adb pull /vendor/firmware "$OUT_DIR/vendor_firmware" >/dev/null

# Pull wlan config directory.
echo "[i] Pulling /vendor/firmware/wlan ..."
adb pull /vendor/firmware/wlan "$OUT_DIR/vendor_firmware_wlan" >/dev/null

# Optional: wpa_supplicant configs
if adb shell test -d /vendor/etc/wifi 2>/dev/null; then
  echo "[i] Pulling /vendor/etc/wifi ..."
  adb pull /vendor/etc/wifi "$OUT_DIR/vendor_etc_wifi" >/dev/null
fi

# Create a minimal staged set
mkdir -p "$OUT_DIR/staged/postmarketos" "$OUT_DIR/staged/postmarketos/wlan"

for f in $FW_FILES; do
  if [ -f "$OUT_DIR/vendor_firmware/$f" ]; then
    cp -a "$OUT_DIR/vendor_firmware/$f" "$OUT_DIR/staged/postmarketos/$f"
  else
    echo "[!] Missing expected firmware file: $f" >&2
  fi
done

for f in $FW_OPTIONAL; do
  if [ -f "$OUT_DIR/vendor_firmware/$f" ]; then
    cp -a "$OUT_DIR/vendor_firmware/$f" "$OUT_DIR/staged/postmarketos/$f"
  fi
done

for f in $WLAN_CFG_FILES; do
  if [ -f "$OUT_DIR/vendor_firmware_wlan/$f" ]; then
    cp -a "$OUT_DIR/vendor_firmware_wlan/$f" "$OUT_DIR/staged/postmarketos/wlan/$f"
  else
    echo "[!] Missing expected WLAN config file: $f" >&2
  fi
done

# Hashes
( cd "$OUT_DIR/staged" && find . -type f -maxdepth 4 -print0 | sort -z | xargs -0 sha512sum ) > "$OUT_DIR/staged.sha512"

echo "[ok] Done. Staged files:"
find "$OUT_DIR/staged" -type f | sed 's#^# - #' 

echo "[ok] Hashes written to: $OUT_DIR/staged.sha512"
