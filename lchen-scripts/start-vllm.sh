#!/usr/bin/env bash
# tmux new -s api
set -euo pipefail
### ========= 配置 =========
ENV_NAME="evolve"   # 你的 conda 环境
# MODEL_DIR="/mnt/shared-storage-user/formalverification-shared/openai-community/Qwen/Qwen2.5-0.5B"
# SERVED_MODEL_NAME="qwen2.5-0.5b-local"
# MODEL_DIR="/mnt/shared-storage-user/formalverification-shared/openai-community/Qwen/Qwen3-4B-Instruct-2507/snapshots/eb25fbe4f35f7147763bc24445679d1c00588d89"
# SERVED_MODEL_NAME="qwen3-4b-instruct-2507"
MODEL_DIR="/mnt/shared-storage-user/formalverification-shared/openai-community/Qwen/Qwen3-30B-A3B-Instruct-2507/snapshots/3d729a084f14c9502775d59d95c71385293f5518"
SERVED_MODEL_NAME="Qwen3-30B-A3B-Instruct-2507"

PORT=8000
API_KEY="local-anything"

# 两张卡
export CUDA_VISIBLE_DEVICES="0,1"
TP=2

# 吞吐与上下文
GPU_MEM_UTIL="0.95"
MAX_NUM_SEQS=512
MAX_MODEL_LEN=128000
DTYPE="auto"

# vLLM 调试日志（出问题更好排查）
export VLLM_LOGGING_LEVEL=DEBUG

### ========= 预检 =========
echo "[CHECK] conda env: $ENV_NAME"
if ! command -v conda >/dev/null 2>&1; then
  # 显式加载 conda.sh（非必须，但能帮助一些登陆节省环境）
  if [ -f "/home/chenlin1/miniconda3/etc/profile.d/conda.sh" ]; then
    # shellcheck disable=SC1091
    source "/home/chenlin1/miniconda3/etc/profile.d/conda.sh"
  fi
fi
# 确认 conda 环境存在
conda env list | awk '{print $1}' | grep -qx "$ENV_NAME" || {
  echo "[ERROR] 未找到 conda 环境 '$ENV_NAME'。请先创建并安装 vllm："
  echo "       conda create -n $ENV_NAME python=3.10 -y && conda run -n $ENV_NAME pip install -U vllm"
  exit 1
}

echo "[CHECK] nvidia-smi"
if ! nvidia-smi >/dev/null 2>&1; then
  echo "[ERROR] 运行 nvidia-smi 失败。当前会话看不到 GPU 或驱动未就绪。"
  echo "        - 确认在 GPU 节点上执行（Slurm 用 srun/sbatch 上 GPU 节点）"
  echo "        - 如在容器内，启动时需 '--gpus all'，并确保 NVIDIA 驱动库已挂载进容器"
  exit 1
fi

echo "[CHECK] libcuda.so.1"
if ! ldconfig -p 2>/dev/null | grep -q 'libcuda.so.1'; then
  echo "[WARN] 系统未通过 ldconfig 发现 libcuda.so.1（驱动库）。"
  echo "      若是模块化集群，请 'module load cuda/12.x' 或联系管理员确认驱动路径。"
fi

echo "[CHECK] python & vLLM in $ENV_NAME"
conda run -n "$ENV_NAME" --no-capture-output python - <<'PY'
import sys, importlib.util
print("PY:", sys.executable)
print("CUDA_VISIBLE_DEVICES:", __import__("os").environ.get("CUDA_VISIBLE_DEVICES"))
spec = importlib.util.find_spec("vllm")
print("vLLM found at:", spec.origin if spec else None)
PY

### ========= 启动 vLLM =========
echo "[INFO] Using MODEL_DIR=$MODEL_DIR"
echo "[INFO] Served model name=$SERVED_MODEL_NAME"
echo "[INFO] CUDA_VISIBLE_DEVICES=$CUDA_VISIBLE_DEVICES (TP=$TP)"
echo "[INFO] Endpoint: http://localhost:$PORT/v1  (API_KEY=$API_KEY)"

exec conda run -n "$ENV_NAME" --no-capture-output \
python -m vllm.entrypoints.openai.api_server \
  --model "$MODEL_DIR" \
  --served-model-name "$SERVED_MODEL_NAME" \
  --tensor-parallel-size "$TP" \
  --gpu-memory-utilization "$GPU_MEM_UTIL" \
  --max-model-len "$MAX_MODEL_LEN" \
  --max-num-seqs "$MAX_NUM_SEQS" \
  --dtype "$DTYPE" \
  --trust-remote-code \
  --port "$PORT" \
  --api-key "$API_KEY"
