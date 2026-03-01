#!/usr/bin/env bash
set -euo pipefail

ROOT="/Users/ashg/Documents/New project"
SORA_CLI="/Users/ashg/.codex/skills/sora/scripts/sora.py"
PYTHONPATH_DIR="/tmp/openai_pkg"

if [[ -z "${OPENAI_API_KEY:-}" ]]; then
  echo "OPENAI_API_KEY is not set" >&2
  exit 1
fi

export PYTHONPATH="$PYTHONPATH_DIR"
cd "$ROOT"

mkdir -p edits/scenes exports/scenes edits/final exports/final

# Scene durations and continuity references.
SCENES=(01 02 03 04 05 06 07)
SECONDS=(4 4 4 4 4 8 4)
REFS=(
  "exports/anchors/anchor-01-dentist-a-thumb.webp"
  "exports/anchors/anchor-01-dentist-a-thumb.webp"
  "exports/anchors/anchor-04-supercar-thumb.webp"
  "exports/anchors/anchor-02-dentist-b-thumb.webp"
  "exports/anchors/anchor-03-office-thumb.webp"
  "exports/anchors/anchor-03-office-thumb.webp"
  "exports/anchors/anchor-04-supercar-thumb.webp"
)

for i in "${!SCENES[@]}"; do
  s="${SCENES[$i]}"
  sec="${SECONDS[$i]}"
  ref="${REFS[$i]}"

  echo "=== Scene $s / v1 create-and-poll ==="
  python3 "$SORA_CLI" create-and-poll \
    --model sora-2 \
    --prompt-file "edits/scenes/scene-${s}-v1.txt" \
    --no-augment \
    --input-reference "$ref" \
    --size 1280x720 \
    --seconds "$sec" \
    --download --variant video \
    --out "exports/scenes/scene-${s}-v1.mp4" \
    --json-out "edits/scenes/scene-${s}-v1.json"

  v1_id=$(jq -r '.final.id // .id' "edits/scenes/scene-${s}-v1.json")
  if [[ -z "$v1_id" || "$v1_id" == "null" ]]; then
    echo "Failed to extract v1 id for scene $s" >&2
    exit 1
  fi

  echo "=== Scene $s / v2 remix + poll ==="
  python3 "$SORA_CLI" remix \
    --id "$v1_id" \
    --prompt-file "edits/scenes/scene-${s}-v2.txt" \
    --no-augment \
    --json-out "edits/scenes/scene-${s}-v2-create.json"

  v2_id=$(jq -r '.id' "edits/scenes/scene-${s}-v2-create.json")
  if [[ -z "$v2_id" || "$v2_id" == "null" ]]; then
    echo "Failed to extract v2 id for scene $s" >&2
    exit 1
  fi

  python3 "$SORA_CLI" poll \
    --id "$v2_id" \
    --download --variant video \
    --out "exports/scenes/scene-${s}-v2.mp4" \
    --json-out "edits/scenes/scene-${s}-v2-final.json"

  echo "=== Scene $s / v3 remix + poll ==="
  python3 "$SORA_CLI" remix \
    --id "$v2_id" \
    --prompt-file "edits/scenes/scene-${s}-v3.txt" \
    --no-augment \
    --json-out "edits/scenes/scene-${s}-v3-create.json"

  v3_id=$(jq -r '.id' "edits/scenes/scene-${s}-v3-create.json")
  if [[ -z "$v3_id" || "$v3_id" == "null" ]]; then
    echo "Failed to extract v3 id for scene $s" >&2
    exit 1
  fi

  python3 "$SORA_CLI" poll \
    --id "$v3_id" \
    --download --variant video \
    --out "exports/scenes/scene-${s}-v3.mp4" \
    --json-out "edits/scenes/scene-${s}-v3-final.json"

  # Default final selection strategy from the plan implementation: choose v3 as polished version.
  echo "=== Scene $s / final sora-2-pro re-render from v3 prompt ==="
  python3 "$SORA_CLI" create-and-poll \
    --model sora-2-pro \
    --prompt-file "edits/scenes/scene-${s}-v3.txt" \
    --no-augment \
    --input-reference "$ref" \
    --size 1280x720 \
    --seconds "$sec" \
    --download --variant video \
    --out "exports/final/scene-${s}-final-pro.mp4" \
    --json-out "edits/final/scene-${s}-final-pro.json"
done

echo "Pipeline complete."
