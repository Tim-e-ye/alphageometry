#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_DIR"

CONDA_BIN="/root/miniconda3/bin/conda"
ENV_NAME="ag"
ENV_PY="/root/miniconda3/envs/${ENV_NAME}/bin/python"
ENV_PIP="/root/miniconda3/envs/${ENV_NAME}/bin/pip"

echo "=== [1/4] Creating CPython 3.10.14 Conda environment (${ENV_NAME}) ==="
if [ ! -x "$ENV_PY" ]; then
  "$CONDA_BIN" create -n "$ENV_NAME" --override-channels \
    -c https://mirrors.tuna.tsinghua.edu.cn/anaconda/cloud/conda-forge \
    python=3.10.14 "python_abi=3.10=*_cp310" jax=0.4.6 jaxlib=0.4.6 libgrpc=1.52 libabseil -y
fi
"$ENV_PY" --version

echo "=== [2/4] Installing pinned lockfile dependencies ==="
"$ENV_PY" -c "
skip = {'jax', 'jaxlib', 'seqio-nightly', 'tfds-nightly'}
out = ['setuptools==68.2.2']
for line in open('requirements.txt'):
    s = line.strip()
    if '==' in s and not s.startswith(('#', '-', ' ')):
        spec = s.split()[0]
        name = spec.split('==')[0].split('[')[0].lower()
        if name not in skip:
            out.append(spec)
open('/tmp/req_pinned.txt', 'w').write('\n'.join(out) + '\n')
print('Prepared', len(out), 'packages')
"
"$ENV_PIP" install --no-deps -r /tmp/req_pinned.txt \
  -i http://mirrors.aliyun.com/pypi/simple \
  --extra-index-url https://pypi.tuna.tsinghua.edu.cn/simple \
  --trusted-host mirrors.aliyun.com

echo "=== [3/4] Cloning google-research/meliad (pinned Jan 2024 commit e8af054) ==="
source /etc/network_turbo
MELIAD_PATH="$REPO_DIR/meliad_lib/meliad"
MELIAD_COMMIT="e8af0543441222c1c4c60d58803511f7cf92908b"
if [ ! -d "$MELIAD_PATH/.git" ]; then
  mkdir -p "$(dirname "$MELIAD_PATH")"
  git clone https://github.com/google-research/meliad "$MELIAD_PATH"
fi
git -C "$MELIAD_PATH" checkout "$MELIAD_COMMIT"

echo "=== [4/4] Downloading official 151M checkpoint & vocab via 16-thread HF downloader ==="
FS_CACHE="/root/autodl-fs/alphageometry_cache/ag_ckpt_vocab"
mkdir -p "$FS_CACHE"
for f in geometry.757.model geometry.757.vocab; do
  if [ ! -s "$FS_CACHE/$f" ]; then
    curl -fL -o "$FS_CACHE/$f" "https://huggingface.co/Wauplin/alphageometry/resolve/main/$f"
  fi
done
if [ ! -s "$FS_CACHE/checkpoint_10999999" ]; then
  "$ENV_PY" "$REPO_DIR/scripts/fast_hf_download.py" \
    "https://huggingface.co/Wauplin/alphageometry/resolve/main/checkpoint_10999999" \
    "$FS_CACHE/checkpoint_10999999" 16
fi
ln -sfn "$FS_CACHE" "$REPO_DIR/ag_ckpt_vocab"
ls -lh "$REPO_DIR/ag_ckpt_vocab/"

echo "=== Setup Complete! ==="
