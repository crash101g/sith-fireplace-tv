#!/usr/bin/env bash
# Runs the AI upscale on Kaggle's free GPU, start to finish, from the terminal.
# Needs: the Kaggle CLI, logged in (kaggle auth login), with a phone-verified
# account (Kaggle requires it for GPUs), and work/upscale_input.mkv
# (made by build.sh). Leaves work/sith_upscaled.mp4 for UPSCALE=1 ./build.sh,
# which also calls this script automatically when that file is missing.
set -euo pipefail
cd "$(dirname "$0")/.."
K="${KAGGLE:-kaggle}"
USER_NAME=$("$K" config view | sed -n 's/^- username: //p')
[ -n "$USER_NAME" ] || { echo "Log in first: kaggle auth login"; exit 1; }
[ -f work/upscale_input.mkv ] || { echo "Run PREP_UPSCALE=1 ./build.sh first"; exit 1; }
DS="$USER_NAME/sith-upscale-input"; KN="$USER_NAME/sith-upscale"
W=work/kaggle; mkdir -p "$W/dataset" "$W/kernel" "$W/output"

# 1. Upload the input as a PRIVATE dataset (the footage must not be shared).
ln -f work/upscale_input.mkv "$W/dataset/upscale_input.mkv"
cat > "$W/dataset/dataset-metadata.json" <<J
{"title": "sith-upscale-input", "id": "$DS", "licenses": [{"name": "other"}]}
J
if "$K" datasets status "$DS" >/dev/null 2>&1; then
  # Already uploaded; REUPLOAD=1 replaces it (e.g. after changing the loop).
  [ "${REUPLOAD:-0}" = 1 ] && "$K" datasets version -p "$W/dataset" -m "update" -q
else
  "$K" datasets create -p "$W/dataset" -q    # private unless --public
fi
until [ "$("$K" datasets status "$DS" 2>/dev/null)" = ready ]; do sleep 10; done

# 2. Push and run the GPU job (private notebook, GPU + internet on).
cp kaggle/kernel.py "$W/kernel/kernel.py"
cat > "$W/kernel/kernel-metadata.json" <<J
{"id": "$KN", "title": "sith-upscale", "code_file": "kernel.py", "language": "python",
 "kernel_type": "script", "is_private": true, "enable_gpu": true, "enable_internet": true,
 "machine_shape": "NvidiaTeslaT4", "dataset_sources": ["$DS"], "competition_sources": [], "kernel_sources": []}
J
"$K" kernels push -p "$W/kernel" --accelerator NvidiaTeslaT4   # GPU T4 x2 (uses 1)

# 3. Wait for it, then download the result.
while :; do
  s=$("$K" kernels status "$KN" 2>&1 | grep -oiE 'complete|error|cancel[a-z]*|running|queued' | head -1 || true)
  echo "$(date +%H:%M) status: ${s:-unknown}"
  case "$(echo "$s" | tr "[:upper:]" "[:lower:]")" in complete) break ;; error|cancel*) "$K" kernels output "$KN" -p "$W/output" || true; exit 1 ;; esac
  sleep 60
done
"$K" kernels output "$KN" -p "$W/output"
mv "$W/output/sith_upscaled.mp4" work/sith_upscaled.mp4
echo "Done: work/sith_upscaled.mp4 (UPSCALE=1 ./build.sh uses it)"
