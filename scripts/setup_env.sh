#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_DIR"

CONDA_BIN="/root/miniconda3/bin/conda"
ENV_NAME="ag"
ENV_PY="/root/miniconda3/envs/${ENV_NAME}/bin/python"
ENV_PIP="/root/miniconda3/envs/${ENV_NAME}/bin/pip"

echo "=== [1/4] Creating Python 3.10.9 Conda environment (${ENV_NAME}) ==="
if [ ! -x "$ENV_PY" ]; then
  "$CONDA_BIN" create -n "$ENV_NAME" --override-channels -c https://mirrors.tuna.tsinghua.edu.cn/anaconda/pkgs/main python=3.10.9 -y
fi
"$ENV_PY" --version

echo "=== [2/4] Installing pinned Python dependencies ==="
if ! "$ENV_PIP" install --require-hashes -r requirements.txt -i https://pypi.tuna.tsinghua.edu.cn/simple; then
  echo "[WARN] Tsinghua mirror hash check failed, retrying with official PyPI via network_turbo..."
  source /etc/network_turbo
  "$ENV_PIP" install --require-hashes -r requirements.txt -i https://pypi.org/simple
fi

echo "=== [3/4] Cloning google-research/meliad ==="
source /etc/network_turbo
MELIAD_PATH="$REPO_DIR/meliad_lib/meliad"
if [ ! -d "$MELIAD_PATH/.git" ]; then
  mkdir -p "$(dirname "$MELIAD_PATH")"
  git clone --depth 1 https://github.com/google-research/meliad "$MELIAD_PATH"
fi

echo "=== [4/4] Downloading official 151M checkpoint & vocab to AutoDL-FS cache ==="
FS_CACHE="/root/autodl-fs/alphageometry_cache/ag_ckpt_vocab"
mkdir -p "/root/autodl-fs/alphageometry_cache"
if [ ! -f "$FS_CACHE/geometry.757.model" ]; then
  /root/miniconda3/envs/${ENV_NAME}/bin/gdown --folder https://bit.ly/alphageometry -O "$FS_CACHE"
fi
ln -sfn "$FS_CACHE" "$REPO_DIR/ag_ckpt_vocab"
ls -lh "$REPO_DIR/ag_ckpt_vocab/"

echo "=== Setup Complete! ==="
