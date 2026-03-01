#!/usr/bin/env bash
set -euo pipefail

cd "/Users/ashg/Documents/New project"
export PYTHONPATH="/tmp/openai_pkg"
SORA="/Users/ashg/.codex/skills/sora/scripts/sora.py"

run_scene() {
  local scene="$1"; shift
  local seconds="$1"; shift
  local prompt="$1"; shift
  local ref="$1"; shift
  echo "=== scene-${scene} final-v6 (pro) ==="
  python3 "$SORA" create-and-poll \
    --model sora-2-pro \
    --prompt-file "$prompt" \
    --no-augment \
    --input-reference "$ref" \
    --size 1280x720 \
    --seconds "$seconds" \
    --download --variant video \
    --out "exports/final-v6/scene-${scene}-final-v6-pro.mp4" \
    --json-out "edits/final-v6/scene-${scene}-final-v6-pro.json"
}

run_scene 01 4 edits/v6/scene-01-v6.txt exports/anchors/anchor-01-dentist-a-thumb.webp
run_scene 02 12 edits/v6/scene-02-v6.txt exports/anchors/anchor-04-supercar-thumb.webp
run_scene 03 4 edits/v6/scene-03-v6.txt exports/anchors/anchor-03-office-thumb.webp
run_scene 04 4 edits/v6/scene-04-v6.txt exports/anchors/anchor-03-office-thumb.webp
run_scene 05 8 edits/v6/scene-05-v6.txt exports/anchors/anchor-04-supercar-thumb.webp

echo "v6 final pro renders complete"
