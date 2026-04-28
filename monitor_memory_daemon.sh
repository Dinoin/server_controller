#!/bin/bash
# =============================================================================
# monitor_memory_daemon.sh - 系統記憶體監控守護程序
# 功能：持續監控記憶體可用率，當 <10% (使用率 >90%) 時自動記錄高記憶體程序
# 使用：pm2 start {此腳本} --name mem-monitor --interpreter bash
# 日誌：寫入 $LOG_FILE (預設放在腳本目錄中)
# 作者：Perplexity 協助生成 (2026)
# =============================================================================

# 配置區：調整此處
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"  # 腳本所在目錄
LOG_FILE="${SCRIPT_DIR}/mem_crisis.log"                    # 同目錄日誌
CHECK_INTERVAL=1                    # 檢查間隔秒數
MEM_THRESHOLD=10                    # 可用記憶體閾值 % (< 此值觸發警報)

while true; do
  # 安全計算可用記憶體率 - 防除零
  MEM_INFO=$(awk '/MemTotal:/{total=$2} /MemAvailable:/{avail=$2} END{
    if (total > 0 && avail >= 0) {
      printf "%.1f", (avail/total)*100
    } else {
      print "0"
    }
  }' /proc/meminfo)
  
  if (( $(echo "$MEM_INFO < $MEM_THRESHOLD" | bc -l) )); then
    echo "$(date '+%Y-%m-%d %H:%M:%S'): CRITICAL: Only ${MEM_INFO}% memory available! (threshold: ${MEM_THRESHOLD}%)" | tee -a "$LOG_FILE"
    echo "=== 高記憶體程序 TOP 10 ===" | tee -a "$LOG_FILE"
    ps -eo pid,user,%mem,%cpu,cmd --sort=-%mem | head -10 | tee -a "$LOG_FILE"
    echo "----------------------------------------" | tee -a "$LOG_FILE"
  fi
  
  sleep "$CHECK_INTERVAL"
done