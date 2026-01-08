# nvidia-smi -i 0,1 --query-compute-apps=pid,process_name,used_memory --format=csv
# pids=(2966309 2966311)
# # 1) 先温柔再强硬：按“进程组”杀，能把它们的子进程一并带走
# for pid in "${pids[@]}"; do
#   echo "Kill group of $pid"
#   pgid=$(ps -o pgid= -p $pid | tr -d ' ')
#   if [[ -n "$pgid" ]]; then
#     kill -TERM -"$pgid" 2>/dev/null || true
#   else
#     kill -TERM "$pid" 2>/dev/null || true
#   fi
# done
# sleep 2
# for pid in "${pids[@]}"; do
#   pgid=$(ps -o pgid= -p $pid | tr -d ' ')
#   if [[ -n "$pgid" ]]; then
#     kill -KILL -"$pgid" 2>/dev/null || true
#   else
#     kill -KILL "$pid" 2>/dev/null || true
#   fi
# done

# # 2) 兜底把孤儿子进程再扫一遍
# pkill -f "vllm.*(api_server|engine|gpu_worker)" || true
# pkill -f "python .*vllm.entrypoints.openai.api_server" || true

# # 3) 确认显存已释放
# nvidia-smi -i 0,1

# 按 GPU 0,1 列出占用的 PID
mapfile -t PIDS < <(sudo nvidia-smi -i 0,1 \
  --query-compute-apps=pid --format=csv,noheader | tr -d ' ' | sort -u)

if [[ ${#PIDS[@]} -eq 0 || -z "${PIDS[0]}" ]]; then
  echo "[INFO] No compute apps on GPU 0/1."
else
  echo "[INFO] Target PIDs: ${PIDS[*]}"

  # 先 TERM 进程组，再 KILL（只对仍存活者）
  for pid in "${PIDS[@]}"; do
    [[ -z "$pid" ]] && continue
    pgid=$(sudo ps -o pgid= -p "$pid" 2>/dev/null | tr -d ' ')
    if [[ -n "$pgid" ]]; then
      echo "[TERM] PGID=$pgid (from PID=$pid)"
      sudo kill -TERM -- -"${pgid}" 2>/dev/null || true
    else
      echo "[TERM] PID=$pid"
      sudo kill -TERM "$pid" 2>/dev/null || true
    fi
  done

  sleep 3

  for pid in "${PIDS[@]}"; do
    [[ -z "$pid" ]] && continue
    if sudo kill -0 "$pid" 2>/dev/null; then
      pgid=$(sudo ps -o pgid= -p "$pid" 2>/dev/null | tr -d ' ')
      if [[ -n "$pgid" ]]; then
        echo "[KILL] PGID=$pgid (from PID=$pid)"
        sudo kill -KILL -- -"${pgid}" 2>/dev/null || true
      else
        echo "[KILL] PID=$pid"
        sudo kill -KILL "$pid" 2>/dev/null || true
      fi
    fi
  done
fi

# 检查是否已释放
nvidia-smi -i 0,1 --query-compute-apps=pid,process_name,used_memory --format=csv
