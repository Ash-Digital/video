#!/usr/bin/env bash
set -euo pipefail

cd "/Users/ashg/Documents/New project"
export PYTHONPATH="/tmp/openai_pkg"
SORA="/Users/ashg/.codex/skills/sora/scripts/sora.py"

mkdir -p exports/final-v9 edits/final-v9

run_scene() {
  local scene="$1"; shift
  local seconds="$1"; shift
  local prompt="$1"; shift
  local ref="$1"; shift
  echo "=== scene-${scene} final-v9 (pro) ==="
  python3 "$SORA" create-and-poll \
    --model sora-2-pro \
    --prompt-file "$prompt" \
    --no-augment \
    --input-reference "$ref" \
    --size 1280x720 \
    --seconds "$seconds" \
    --download --variant video \
    --out "exports/final-v9/scene-${scene}-final-v9-pro.mp4" \
    --json-out "edits/final-v9/scene-${scene}-final-v9-pro.json"
}

run_scene 01 4 edits/v9/scene-01-v9.txt exports/anchors/anchor-03-office-thumb.webp
run_scene 02 12 edits/v9/scene-02-v9.txt exports/anchors/anchor-04-supercar-thumb.webp
run_scene 03 4 edits/v9/scene-03-v9.txt exports/anchors/anchor-03-office-thumb.webp
run_scene 04 4 edits/v9/scene-04-v9.txt exports/anchors/anchor-03-office-thumb.webp
run_scene 05 8 edits/v9/scene-05-v9.txt exports/anchors/anchor-04-supercar-thumb.webp

echo "v9 final pro renders complete"
