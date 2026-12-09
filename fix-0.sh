#!/usr/bin/env bash
set -euo pipefail

# 預設值：起始日期為今天，跑 3 個工作日
START_DATE="${1:-$(date +%Y%m%d)}"
TARGET_DAYS="${2:-3}"
DRY_RUN="${3:-}"

SCRIPT_CMD="./fix_hmm_dir.py --move"

if ! [[ "$TARGET_DAYS" =~ ^[1-9][0-9]*$ ]]; then
  echo "錯誤：天數必須是大於 0 的正整數，目前輸入: '$TARGET_DAYS'" >&2
  exit 1
fi

# 跨平台日期轉秒數函式（支援 GNU date 與 macOS/BSD date）
to_epoch() {
  local d="$1" # YYYYMMDD
  local y="${d:0:4}"
  local m="${d:4:2}"
  local day="${d:6:2}"

  if date -d "${y}-${m}-${day}" +%s >/dev/null 2>&1; then
    date -d "${y}-${m}-${day}" +%s
  elif date -j -f "%Y-%m-%d" "${y}-${m}-${day}" +%s >/dev/null 2>&1; then
    date -j -f "%Y-%m-%d" "${y}-${m}-${day}" +%s
  else
    echo "錯誤：無法解析日期 '$d'（格式需為 YYYYMMDD）" >&2
    exit 1
  fi
}

from_epoch_ymd() {
  local ts="$1"
  if date -d "@${ts}" +%Y%m%d >/dev/null 2>&1; then
    date -d "@${ts}" +%Y%m%d
  else
    date -j -r "${ts}" +%Y%m%d
  fi
}

get_weekday() {
  local ts="$1"
  # 1=Mon .. 6=Sat, 7=Sun
  if date -d "@${ts}" +%u >/dev/null 2>&1; then
    date -d "@${ts}" +%u
  else
    date -j -r "${ts}" +%u
  fi
}

cur_ts="$(to_epoch "$START_DATE")"
ran_count=0

echo "起始日期: $START_DATE | 目標工作日數: $TARGET_DAYS${DRY_RUN:+ | 模式: DRY-RUN}"
echo "----------------------------------------"

while [ "$ran_count" -lt "$TARGET_DAYS" ]; do
  dow="$(get_weekday "$cur_ts")"
  ymd="$(from_epoch_ymd "$cur_ts")"

  # 6 = 週六, 7 = 週日
  if [ "$dow" -eq 6 ] || [ "$dow" -eq 7 ]; then
    echo "[跳過週末] $ymd (星期$( [ "$dow" -eq 6 ] && echo "六" || echo "日" ))"
  else
    ran_count=$((ran_count + 1))
    echo "[$ran_count/$TARGET_DAYS] 執行: $SCRIPT_CMD $ymd"
    if [ "$DRY_RUN" != "--dry-run" ]; then
      $SCRIPT_CMD "$ymd"
    fi
  fi

  cur_ts=$((cur_ts - 86400))
done

echo "----------------------------------------"
echo "完成：共執行 $ran_count 個工作日。"
