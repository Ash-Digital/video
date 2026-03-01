#!/usr/bin/env bash
set -euo pipefail
export PYTHONPATH="/tmp/openai_pkg"
SORA="/Users/ashg/.codex/skills/sora/scripts/sora.py"
cd "/Users/ashg/Documents/New project"

# Scene 06 (8s)
python3 "$SORA" create-and-poll --model sora-2 --prompt-file edits/scenes/scene-06-v1.txt --no-augment --input-reference exports/anchors/anchor-03-office-thumb.webp --size 1280x720 --seconds 8 --download --variant video --out exports/scenes/scene-06-v1.mp4 --json-out edits/scenes/scene-06-v1.json
python3 "$SORA" remix --id "$(jq -r '.final.id // .id' edits/scenes/scene-06-v1.json)" --prompt-file edits/scenes/scene-06-v2.txt --no-augment --json-out edits/scenes/scene-06-v2-create.json
python3 "$SORA" poll --id "$(jq -r '.id' edits/scenes/scene-06-v2-create.json)" --download --variant video --out exports/scenes/scene-06-v2.mp4 --json-out edits/scenes/scene-06-v2-final.json
python3 "$SORA" remix --id "$(jq -r '.id' edits/scenes/scene-06-v2-create.json)" --prompt-file edits/scenes/scene-06-v3.txt --no-augment --json-out edits/scenes/scene-06-v3-create.json
python3 "$SORA" poll --id "$(jq -r '.id' edits/scenes/scene-06-v3-create.json)" --download --variant video --out exports/scenes/scene-06-v3.mp4 --json-out edits/scenes/scene-06-v3-final.json
python3 "$SORA" create-and-poll --model sora-2-pro --prompt-file edits/scenes/scene-06-v3.txt --no-augment --input-reference exports/anchors/anchor-03-office-thumb.webp --size 1280x720 --seconds 8 --download --variant video --out exports/final/scene-06-final-pro.mp4 --json-out edits/final/scene-06-final-pro.json

# Scene 07 (4s)
python3 "$SORA" create-and-poll --model sora-2 --prompt-file edits/scenes/scene-07-v1.txt --no-augment --input-reference exports/anchors/anchor-04-supercar-thumb.webp --size 1280x720 --seconds 4 --download --variant video --out exports/scenes/scene-07-v1.mp4 --json-out edits/scenes/scene-07-v1.json
python3 "$SORA" remix --id "$(jq -r '.final.id // .id' edits/scenes/scene-07-v1.json)" --prompt-file edits/scenes/scene-07-v2.txt --no-augment --json-out edits/scenes/scene-07-v2-create.json
python3 "$SORA" poll --id "$(jq -r '.id' edits/scenes/scene-07-v2-create.json)" --download --variant video --out exports/scenes/scene-07-v2.mp4 --json-out edits/scenes/scene-07-v2-final.json
python3 "$SORA" remix --id "$(jq -r '.id' edits/scenes/scene-07-v2-create.json)" --prompt-file edits/scenes/scene-07-v3.txt --no-augment --json-out edits/scenes/scene-07-v3-create.json
python3 "$SORA" poll --id "$(jq -r '.id' edits/scenes/scene-07-v3-create.json)" --download --variant video --out exports/scenes/scene-07-v3.mp4 --json-out edits/scenes/scene-07-v3-final.json
python3 "$SORA" create-and-poll --model sora-2-pro --prompt-file edits/scenes/scene-07-v3.txt --no-augment --input-reference exports/anchors/anchor-04-supercar-thumb.webp --size 1280x720 --seconds 4 --download --variant video --out exports/final/scene-07-final-pro.mp4 --json-out edits/final/scene-07-final-pro.json

echo "Scenes 06-07 complete"
