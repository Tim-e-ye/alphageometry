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

echo "=== [2/4] Installing pinned lockfile dependencies via Tsinghua mirror ==="
"$ENV_PY" -c "
skip = {'jax', 'jaxlib', 'seqio-nightly', 'tfds-nightly'}
out = []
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
echo "=== [2b/4] Installing jax=0.4.6 & jaxlib=0.4.6 via Tsinghua conda-forge ==="
"$CONDA_BIN" install -n "$ENV_NAME" --override-channels \
  -c https://mirrors.tuna.tsinghua.edu.cn/anaconda/cloud/conda-forge \
  -c https://mirrors.tuna.tsinghua.edu.cn/anaconda/pkgs/main \
  jax=0.4.6 jaxlib=0.4.6 libgrpc=1.52 libabseil -y

echo "=== [3/4] Cloning google-research/meliad ==="
source /etc/network_turbo
MELIAD_PATH="$REPO_DIR/meliad_lib/meliad"
if [ ! -d "$MELIAD_PATH/.git" ]; then
  mkdir -p "$(dirname "$MELIAD_PATH")"
  git clone --depth 1 https://github.com/google-research/meliad "$MELIAD_PATH"
fi
unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY all_proxy ALL_PROXY

echo "=== [4/4] Downloading official 151M checkpoint & vocab via HuggingFace + network_turbo to AutoDL-FS ==="
source /etc/network_turbo
FS_CACHE="/root/autodl-fs/alphageometry_cache/ag_ckpt_vocab"
mkdir -p "$FS_CACHE"
for f in geometry.757.model geometry.757.vocab checkpoint_10999999; do
  if [ ! -s "$FS_CACHE/$f" ]; then
    curl -fL -o "$FS_CACHE/$f" "https://huggingface.co/Wauplin/alphageometry/resolve/main/$f"
  fi
done
ln -sfn "$FS_CACHE" "$REPO_DIR/ag_ckpt_vocab"
ls -lh "$REPO_DIR/ag_ckpt_vocab/"

echo "=== Setup Complete! ==="
