#!/bin/bash
# Render HTML ke PNG/PDF dengan Chrome headless (versi Windows, jalankan dari Git Bash).
# Parameter lewat variabel lingkungan:
#   MODE=png SRC=design/screens/beranda.html OUT=design/png/beranda.png W=390 H=844 tools/render.sh
#   MODE=pdf SRC=promo/flyer-a5.html OUT=promo/out/flyer-a5.pdf tools/render.sh
CHROME="${CHROME:-/c/Program Files/Google/Chrome/Application/chrome.exe}"
mkdir -p "$(dirname "$OUT")"
ABS_SRC="$(cd "$(dirname "$SRC")" && pwd)/$(basename "$SRC")"
IN="file:///$(cygpath -m "$ABS_SRC")"
ABS_OUT="$(cygpath -w "$(cd "$(dirname "$OUT")" && pwd)/$(basename "$OUT")")"
if [[ "$MODE" == "png" ]]; then
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor="${SCALE:-2}" \
    --virtual-time-budget=4000 --window-size="${W:-390},${H:-844}" --screenshot="$ABS_OUT" "$IN" 2>/dev/null
else
  "$CHROME" --headless=new --disable-gpu --no-pdf-header-footer --virtual-time-budget=4000 \
    --print-to-pdf="$ABS_OUT" "$IN" 2>/dev/null
fi
[[ -s "$OUT" ]] && echo "OK $OUT" || { echo "GAGAL $OUT"; exit 1; }
