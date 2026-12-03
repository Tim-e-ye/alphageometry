#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_DIR"

ENV_PY="/root/miniconda3/envs/ag/bin/python"
MELIAD_PATH="$REPO_DIR/meliad_lib/meliad"
DATA="$REPO_DIR/ag_ckpt_vocab"
export PYTHONPATH="${PYTHONPATH:-}:$MELIAD_PATH"
export XLA_PYTHON_CLIENT_PREALLOCATE=false

mkdir -p "$REPO_DIR/outputs"

PROBLEMS_FILE="${1:-$REPO_DIR/examples.txt}"
PROBLEM_NAME="${2:-orthocenter}"
MODE="${3:-alphageometry}"
BEAM_SIZE="${4:-2}"
SEARCH_DEPTH="${5:-2}"
BATCH_SIZE="${6:-2}"

OUT_FILE="$REPO_DIR/outputs/${PROBLEM_NAME}_${MODE}.txt"
LOG_FILE="$REPO_DIR/outputs/${PROBLEM_NAME}_${MODE}.log"

DDAR_ARGS=(
  "--defs_file=$REPO_DIR/defs.txt"
  "--rules_file=$REPO_DIR/rules.txt"
)

if [ "$MODE" = "ddar" ]; then
  echo ">>> Running Level 1 (DD+AR Symbolic Only) on [${PROBLEM_NAME}] ..."
  "$ENV_PY" -m alphageometry \
    --alsologtostderr \
    --problems_file="$PROBLEMS_FILE" \
    --problem_name="$PROBLEM_NAME" \
    --mode=ddar \
    --out_file="$OUT_FILE" \
    "${DDAR_ARGS[@]}" 2>&1 | tee "$LOG_FILE"
else
  echo ">>> Running Level 2 (Full AlphaGeometry: 151M LM + DD+AR, beam=${BEAM_SIZE}, depth=${SEARCH_DEPTH}) on [${PROBLEM_NAME}] ..."
  SEARCH_ARGS=(
    "--beam_size=$BEAM_SIZE"
    "--search_depth=$SEARCH_DEPTH"
  )
  LM_ARGS=(
    "--ckpt_path=$DATA"
    "--vocab_path=$DATA/geometry.757.model"
    "--gin_search_paths=$MELIAD_PATH/transformer/configs,$REPO_DIR"
    "--gin_file=base_htrans.gin"
    "--gin_file=size/medium_150M.gin"
    "--gin_file=options/positions_t5.gin"
    "--gin_file=options/lr_cosine_decay.gin"
    "--gin_file=options/seq_1024_nocache.gin"
    "--gin_file=geometry_150M_generate.gin"
    "--gin_param=DecoderOnlyLanguageModelGenerate.output_token_losses=True"
    "--gin_param=TransformerTaskConfig.batch_size=$BATCH_SIZE"
    "--gin_param=TransformerTaskConfig.sequence_length=128"
    "--gin_param=Trainer.restore_state_variables=False"
  )
  "$ENV_PY" -m alphageometry \
    --alsologtostderr \
    --problems_file="$PROBLEMS_FILE" \
    --problem_name="$PROBLEM_NAME" \
    --mode=alphageometry \
    --out_file="$OUT_FILE" \
    "${DDAR_ARGS[@]}" \
    "${SEARCH_ARGS[@]}" \
    "${LM_ARGS[@]}" 2>&1 | tee "$LOG_FILE"
fi
