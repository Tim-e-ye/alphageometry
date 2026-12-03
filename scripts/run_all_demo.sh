#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_DIR"

source /etc/network_turbo
FS_CACHE="/root/autodl-fs/alphageometry_cache/ag_ckpt_vocab"
mkdir -p "$FS_CACHE"
/root/miniconda3/bin/python "$REPO_DIR/scripts/fast_hf_download.py" \
  "https://huggingface.co/Wauplin/alphageometry/resolve/main/checkpoint_10999999" \
  "$FS_CACHE/checkpoint_10999999" 10
ln -sfn "$FS_CACHE" "$REPO_DIR/ag_ckpt_vocab"

unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY all_proxy ALL_PROXY
bash "$REPO_DIR/scripts/run_level2_test.sh" "$REPO_DIR/examples.txt" orthocenter alphageometry 2 2 2
bash "$REPO_DIR/scripts/run_level2_test.sh" "$REPO_DIR/imo_ag_30.txt" translated_imo_2004_p1 alphageometry 4 2 4
echo "=== ALL_LEVEL2_TESTS_FINISHED ==="
