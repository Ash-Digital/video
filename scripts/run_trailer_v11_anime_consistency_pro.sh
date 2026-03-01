#!/usr/bin/env bash
set -euo pipefail

cd "/Users/ashg/Documents/New project"
export PYTHONPATH="/tmp/openai_pkg"
SORA="/Users/ashg/.codex/skills/sora/scripts/sora.py"

mkdir -p exports/anchors-v11 edits/anchors-v11 exports/final-v11-anime edits/final-v11-anime

run_anchor() {
  local name="$1"; shift
  local prompt="$1"; shift
  echo "=== anchor-${name} v11 anime ==="
  python3 "$SORA" create-and-poll \
    --model sora-2-pro \
    --prompt-file "$prompt" \
    --no-augment \
    --size 1280x720 \
    --seconds 4 \
    --download --variant video \
    --out "exports/anchors-v11/anchor-${name}-v11.mp4" \
    --json-out "edits/anchors-v11/anchor-${name}-v11.json"
}

run_anchor office edits/anchors-v11/anchor-office-v11-anime.txt
run_anchor supercar edits/anchors-v11/anchor-supercar-v11-anime.txt

PYTHONPATH=/tmp/video_pkgs python3 - <<'PY'
import imageio.v2 as iio
from pathlib import Path

pairs = [
    (Path('exports/anchors-v11/anchor-office-v11.mp4'), Path('exports/anchors-v11/anchor-office-v11-thumb.webp')),
    (Path('exports/anchors-v11/anchor-supercar-v11.mp4'), Path('exports/anchors-v11/anchor-supercar-v11-thumb.webp')),
]
for video, thumb in pairs:
    r = iio.get_reader(video)
    frame = next(iter(r))
    r.close()
    iio.imwrite(thumb, frame)
    print('Wrote', thumb)
PY

run_scene() {
  local scene="$1"; shift
  local seconds="$1"; shift
  local prompt="$1"; shift
  local ref="$1"; shift
  echo "=== scene-${scene} final-v11-anime (pro) ==="
  python3 "$SORA" create-and-poll \
    --model sora-2-pro \
    --prompt-file "$prompt" \
    --no-augment \
    --input-reference "$ref" \
    --size 1280x720 \
    --seconds "$seconds" \
    --download --variant video \
    --out "exports/final-v11-anime/scene-${scene}-final-v11-anime-pro.mp4" \
    --json-out "edits/final-v11-anime/scene-${scene}-final-v11-anime-pro.json"
}

run_scene 01 4 edits/v11-anime-consistency/scene-01-v11.txt exports/anchors-v11/anchor-office-v11-thumb.webp
run_scene 02 12 edits/v11-anime-consistency/scene-02-v11.txt exports/anchors-v11/anchor-supercar-v11-thumb.webp
run_scene 03 4 edits/v11-anime-consistency/scene-03-v11.txt exports/anchors-v11/anchor-office-v11-thumb.webp
run_scene 04 4 edits/v11-anime-consistency/scene-04-v11.txt exports/anchors-v11/anchor-office-v11-thumb.webp
run_scene 05 8 edits/v11-anime-consistency/scene-05-v11.txt exports/anchors-v11/anchor-supercar-v11-thumb.webp

echo "v11 anime consistency pro renders complete"
