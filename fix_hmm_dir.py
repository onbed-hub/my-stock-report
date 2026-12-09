#!/usr/bin/env python
# -*- coding: UTF-8 -*-

import os
import re
import shutil
import argparse

FILE_PATTERN = re.compile(r"^(.+?)-hmm\.(txt|html)$")


def get_expected_subfolder(stock_id: str) -> str:
    """根據股號開頭的純數字第一碼決定子目錄"""
    pure_id = stock_id.split(".")[0]
    if pure_id.isdigit():
        return pure_id[-1]
    return "other"


def fix_hmm_subfolders(base_hmm_dir: str, dry_run: bool = True) -> None:
    if not os.path.isdir(base_hmm_dir):
        print(f"❌ 找不到目錄：{base_hmm_dir}")
        return

    moved_count = 0
    skipped_count = 0
    conflict_count = 0

    for root, _, files in os.walk(base_hmm_dir):
        rel_dir = os.path.relpath(root, base_hmm_dir)
        current_subfolder = "." if rel_dir == "." else rel_dir.split(os.sep)[0]

        for filename in sorted(files):
            match = FILE_PATTERN.match(filename)
            if not match:
                continue

            stock_id = match.group(1)
            expected_subfolder = get_expected_subfolder(stock_id)

            if current_subfolder == expected_subfolder:
                skipped_count += 1
                continue

            src_path = os.path.join(root, filename)
            dst_dir = os.path.join(base_hmm_dir, expected_subfolder)
            dst_path = os.path.join(dst_dir, filename)

            if os.path.exists(dst_path):
                print(f"⚠️ 目標已存在，跳過：{src_path} -> {dst_path}")
                conflict_count += 1
                continue

            action = "[預覽]" if dry_run else "[搬移]"
            print(f"{action} {src_path} -> {dst_path}")

            if not dry_run:
                os.makedirs(dst_dir, exist_ok=True)
                shutil.move(src_path, dst_path)

            moved_count += 1

    print("-" * 60)
    print(f"目標目錄：{base_hmm_dir}")
    print(f"模式：{'乾跑預覽 (未實際搬移)' if dry_run else '正式搬移完成'}")
    print(f"應搬移/已搬移：{moved_count} 個檔案")
    print(f"位置正確略過：{skipped_count} 個檔案")
    print(f"檔名衝突略過：{conflict_count} 個檔案")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="依日期修正 HMM 報告錯誤的子目錄歸檔")
    parser.add_argument(
        "date",
        type=str,
        help="報告日期（格式：YYYYMMDD，例如：20261207）",
    )
    parser.add_argument(
        "-r",
        "--report-root",
        type=str,
        default="report",
        help="報告根目錄（預設：report）",
    )
    parser.add_argument(
        "--move",
        action="store_true",
        help="實際執行搬移；未加此參數時僅做預覽",
    )
    args = parser.parse_args()

    target_hmm_dir = os.path.join(args.report_root, args.date, "hmm")
    fix_hmm_subfolders(target_hmm_dir, dry_run=not args.move)

"""
test@test:~/src/github/my-stock-report$ ./fix_hmm_dir.py --move 20261124
[搬移] report/20261124/hmm/6/0056.TW-hmm.html -> report/20261124/hmm/0/0056.TW-hmm.html
[搬移] report/20261124/hmm/6/0056.TW-hmm.txt -> report/20261124/hmm/0/0056.TW-hmm.txt
[搬移] report/20261124/hmm/6/00646.TW-hmm.html -> report/20261124/hmm/0/00646.TW-hmm.html
[搬移] report/20261124/hmm/6/00646.TW-hmm.txt -> report/20261124/hmm/0/00646.TW-hmm.txt
[搬移] report/20261124/hmm/6/00876.TW-hmm.html -> report/20261124/hmm/0/00876.TW-hmm.html
[搬移] report/20261124/hmm/6/00876.TW-hmm.txt -> report/20261124/hmm/0/00876.TW-hmm.txt
[搬移] report/20261124/hmm/6/00886.TWO-hmm.html -> report/20261124/hmm/0/00886.TWO-hmm.html
[搬移] report/20261124/hmm/6/00886.TWO-hmm.txt -> report/20261124/hmm/0/00886.TWO-hmm.txt
[搬移] report/20261124/hmm/6/00896.TW-hmm.html -> report/20261124/hmm/0/00896.TW-hmm.html
[搬移] report/20261124/hmm/6/00896.TW-hmm.txt -> report/20261124/hmm/0/00896.TW-hmm.txt


"""
