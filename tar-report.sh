#!/bin/bash

# 檢查 report 目錄是否存在
if [ ! -d "report" ]; then
    echo "錯誤：找不到 report 目錄！"
    exit 1
fi

# 判斷使用者是否有帶入起始日期參數
if [ -n "$1" ]; then
    start_date="$1"
    # 取得今天日期 (YYYYMMDD)
    end_date=$(date +"%Y%m%d")

    # 簡單驗證輸入是否為 8 位數字格式
    if [[ ! "$start_date" =~ ^[0-9]{8}$ ]]; then
        echo "錯誤：起始日期格式必須為 YYYYMMDD（例如：20261201）"
        exit 1
    fi

    echo "準備壓縮區間：${start_date} ～ ${end_date}"
    found=0

    for dir in report/*/; do
        if [ -d "$dir" ]; then
            date_str=$(basename "$dir")

            # 只處理資料夾名稱為 8 位數字，且介於 start_date 與 end_date 之間的目錄
            if [[ "$date_str" =~ ^[0-9]{8}$ ]] && [[ "$date_str" -ge "$start_date" ]] && [[ "$date_str" -le "$end_date" ]]; then
                found=1
                tar_file="stock-Quantum-report-${date_str}.tar.gz"
                echo "正在壓縮：report/${date_str} -> ${tar_file}"
                tar czvf "$tar_file" "report/${date_str}"
            fi
        fi
    done

    if [ "$found" -eq 0 ]; then
        echo "在 ${start_date} ～ ${end_date} 區間內沒有找到任何資料夾。"
    else
        echo "指定區間的報表壓縮完成！"
    fi
else
    # 沒有帶參數時，自動走訪 report 底下的所有資料夾
    found=0
    for dir in report/*/; do
        if [ -d "$dir" ]; then
            found=1
            date_str=$(basename "$dir")
            tar_file="stock-Quantum-report-${date_str}.tar.gz"
            echo "正在壓縮：report/${date_str} -> ${tar_file}"
            tar czvf "$tar_file" "report/${date_str}"
        fi
    done

    if [ "$found" -eq 0 ]; then
        echo "report 底下沒有找到任何資料夾。"
    else
        echo "所有報表壓縮完成！"
    fi
fi
