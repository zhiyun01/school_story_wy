#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/pilot_scene/audio/temp_dialogue"
mkdir -p "$OUT"

say_line() {
  local id="$1"
  local voice="$2"
  local rate="$3"
  local text="$4"
  say -v "$voice" -r "$rate" -o "$OUT/$id.aiff" "$text"
}

say_line "P01_MR_001" "Daniel" 178 "Energy does not disappear. It changes form. So if we track where it goes-"
say_line "P02_WI_001" "Junior" 185 "Did anyone else hear that?"
say_line "P03_JO_001" "Eddy (English (US))" 190 "Hear what? Your brain loading?"
say_line "P03_MA_001" "Sandy (English (US))" 185 "Wait. No, he's right."
say_line "P05_WI_001" "Junior" 185 "Mr. Reyes?"
say_line "P05_JO_001" "Eddy (English (US))" 185 "Okay. That's not funny."
say_line "P06_MA_001" "Sandy (English (US))" 175 "What is that?"
say_line "P07_MA_001" "Sandy (English (US))" 195 "William, move!"
say_line "P09_WI_001" "Junior" 175 "No. No, no, no."
say_line "P09_NA_001" "Daniel" 165 "Everyone except William."

echo "Wrote temp dialogue files to $OUT"
