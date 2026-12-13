#!/usr/bin/env bash
# EXPERIMENTAL / SPECIFICATION ONLY — NOT INTEGRATED INTO KERNEL OR PUBLIC PATHS
# STATUS: SPECIFICATION ONLY — non-operational
# Sovereign Covenant Zero-Trust Execution Wrapper (bwrap)
# Usage: ./bubblewrap_containment.sh <model_dir> <input_json> <output_dir>
# Requires explicit local testing; defaults to dry-run / usage.

set -euo pipefail

if [[ $# -lt 3 ]]; then
  echo "SPECIFICATION ONLY — bubblewrap containment script"
  echo "Usage: $0 <model_dir> <input_json> <output_dir>"
  echo "This script is not integrated with TrustOS runtime."
  exit 0
fi

MODEL_DIR="$(realpath "$1")"
INPUT_FILE="$(realpath "$2")"
OUTPUT_DIR="$(realpath "$3")"
RUN_ID="$(uuidgen || echo "local-$(date +%s)")"

if [[ ! -d "$MODEL_DIR" || ! -f "$INPUT_FILE" ]]; then
  echo "ERROR: Valid model directory and input file required." >&2
  exit 1
fi

mkdir -p "$OUTPUT_DIR"
INPUT_HASH="$(sha384sum "$INPUT_FILE" | awk '{print $1}')"

# Minimal, distro-agnostic isolation (guidance from Sovereign Code Steward)
bwrap \
  --unshare-all \
  --die-with-parent \
  --new-session \
  --clearenv \
  --setenv PATH "/usr/bin:/bin" \
  --setenv HOME "/tmp" \
  --setenv TMPDIR "/tmp" \
  --setenv COVENANT_RUN_ID "$RUN_ID" \
  --setenv COVENANT_INPUT_SHA384 "$INPUT_HASH" \
  --tmpfs / \
  --proc /proc \
  --dev /dev \
  --tmpfs /tmp \
  --ro-bind /usr /usr \
  --ro-bind-try /bin /bin \
  --ro-bind-try /lib /lib \
  --ro-bind-try /lib64 /lib64 \
  --ro-bind "$MODEL_DIR" /sandbox/model \
  --ro-bind "$INPUT_FILE" /sandbox/input.json \
  --bind "$OUTPUT_DIR" /sandbox/output \
  --chdir /sandbox \
  /usr/bin/python3 /sandbox/model/inference_entrypoint.py \
    --input /sandbox/input.json \
    --output /sandbox/output/result.json

if [[ -f "$OUTPUT_DIR/result.json" ]]; then
  OUTPUT_HASH="$(sha384sum "$OUTPUT_DIR/result.json" | awk '{print $1}')"
  printf '{"run_id":"%s","input_sha384":"%s","output_sha384":"%s","status":"specification_local_test"}\n' \
    "$RUN_ID" "$INPUT_HASH" "$OUTPUT_HASH" > "$OUTPUT_DIR/manifest.json"
else
  echo "No result.json produced (expected for specification-only test)."
fi
