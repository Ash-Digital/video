#!/usr/bin/env bash
set -euo pipefail

cd "/Users/ashg/Documents/New project"
export PYTHONPATH="/tmp/openai_pkg"
SORA="/Users/ashg/.codex/skills/sora/scripts/sora.py"

mkdir -p exports/final-v10-anime edits/final-v10-anime

run_scene() {
  local scene="$1"; shift
  local seconds="$1"; shift
  local prompt="$1"; shift
  local ref="$1"; shift
  echo "=== scene-${scene} final-v10-anime (pro) ==="
  python3 "$SORA" create-and-poll \
    --model sora-2-pro \
    --prompt-file "$prompt" \
    --no-augment \
    --input-reference "$ref" \
    --size 1280x720 \
    --seconds "$seconds" \
    --download --variant video \
    --out "exports/final-v10-anime/scene-${scene}-final-v10-anime-pro.mp4" \
    --json-out "edits/final-v10-anime/scene-${scene}-final-v10-anime-pro.json"
}

run_scene 01 4 edits/v10-anime/scene-01-v10-anime.txt exports/anchors/anchor-03-office-thumb.webp
run_scene 02 12 edits/v10-anime/scene-02-v10-anime.txt exports/anchors/anchor-04-supercar-thumb.webp
run_scene 03 4 edits/v10-anime/scene-03-v10-anime.txt exports/anchors/anchor-03-office-thumb.webp
run_scene 04 4 edits/v10-anime/scene-04-v10-anime.txt exports/anchors/anchor-03-office-thumb.webp
run_scene 05 8 edits/v10-anime/scene-05-v10-anime.txt exports/anchors/anchor-04-supercar-thumb.webp

echo "v10 anime final pro renders complete"
