#!/usr/bin/env bash
set -euo pipefail
ROOT="/Users/ashg/Documents/New project"
SORA_CLI="/Users/ashg/.codex/skills/sora/scripts/sora.py"
export PYTHONPATH="/tmp/openai_pkg"
cd "$ROOT"

SCENES=(02 03 04 05 06 07)
SECONDS=(4 4 4 4 8 4)
REFS=(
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

  echo "=== Scene $s / v1 ==="
  python3 "$SORA_CLI" create-and-poll --model sora-2 --prompt-file "edits/scenes/scene-${s}-v1.txt" --no-augment --input-reference "$ref" --size 1280x720 --seconds "$sec" --download --variant video --out "exports/scenes/scene-${s}-v1.mp4" --json-out "edits/scenes/scene-${s}-v1.json"
  v1_id=$(jq -r '.final.id // .id' "edits/scenes/scene-${s}-v1.json")

  echo "=== Scene $s / v2 ==="
  python3 "$SORA_CLI" remix --id "$v1_id" --prompt-file "edits/scenes/scene-${s}-v2.txt" --no-augment --json-out "edits/scenes/scene-${s}-v2-create.json"
  v2_id=$(jq -r '.id' "edits/scenes/scene-${s}-v2-create.json")
  python3 "$SORA_CLI" poll --id "$v2_id" --download --variant video --out "exports/scenes/scene-${s}-v2.mp4" --json-out "edits/scenes/scene-${s}-v2-final.json"

  echo "=== Scene $s / v3 ==="
  python3 "$SORA_CLI" remix --id "$v2_id" --prompt-file "edits/scenes/scene-${s}-v3.txt" --no-augment --json-out "edits/scenes/scene-${s}-v3-create.json"
  v3_id=$(jq -r '.id' "edits/scenes/scene-${s}-v3-create.json")
  python3 "$SORA_CLI" poll --id "$v3_id" --download --variant video --out "exports/scenes/scene-${s}-v3.mp4" --json-out "edits/scenes/scene-${s}-v3-final.json"

  echo "=== Scene $s / final-pro ==="
  python3 "$SORA_CLI" create-and-poll --model sora-2-pro --prompt-file "edits/scenes/scene-${s}-v3.txt" --no-augment --input-reference "$ref" --size 1280x720 --seconds "$sec" --download --variant video --out "exports/final/scene-${s}-final-pro.mp4" --json-out "edits/final/scene-${s}-final-pro.json"
done

echo "Remaining scenes complete"
