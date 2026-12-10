#!/bin/bash
# Pakai: bash tools/run-e2e.sh (dari root project, emulator-5554 menyala).
# Jalankan semua flow E2E Android satu per satu, catat ke status.json.
M="$USERPROFILE/.maestro/bin/maestro.bat"
fails=0; n=0
for f in .maestro/flows/*.yaml; do
  name=$(basename "$f" .yaml); n=$((n+1))
  L=.builder/logs/test-android-$name.log; O=.builder/artifacts/test/android/$name
  rm -rf "$O"; mkdir -p "$O"; : > "$L"
  node tools/builder-status.mjs log "$L"
  node tools/builder-status.mjs test "$name" android running
  if "$M" --device emulator-5554 test "$f" --test-output-dir "$O" >> "$L" 2>&1; then st=pass; else st=fail; fails=$((fails+1)); fi
  shot=$(find "$O" -name '*.png' | sort | tail -1)
  node tools/builder-status.mjs test "$name" android $st "$shot" "$L"
  echo "$name: $st"
done
echo "GAGAL: $fails dari $n"
