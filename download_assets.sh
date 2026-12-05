#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
SPRITES_DIR="$SCRIPT_DIR/Sprites"
mkdir -p "$SPRITES_DIR"

curl --fail --location --silent --show-error --retry 3 \
  "https://assets.mixkit.co/active_storage/sfx/955/955.wav" \
  --output "$SPRITES_DIR/incorrect_sfx.wav"

curl --fail --location --silent --show-error --retry 3 \
  "https://assets.mixkit.co/active_storage/sfx/2870/2870.wav" \
  --output "$SPRITES_DIR/correct_sfx.wav"

curl --fail --location --silent --show-error --retry 3 \
  "https://assets.mixkit.co/active_storage/sfx/3124/3124.wav" \
  --output "$SPRITES_DIR/mixkit-modern-technology-select-3124.wav"

curl --fail --location --silent --show-error --retry 3 \
  "https://assets.mixkit.co/active_storage/sfx/1513/1513.wav" \
  --output "$SPRITES_DIR/throw_projectile_sfx.wav"

echo "Assets downloaded to $SPRITES_DIR"