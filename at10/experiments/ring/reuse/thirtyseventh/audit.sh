#!/usr/bin/env bash
# 复查现有结果。顺序检查源码、原始日志、布局报告与表格，跳过新的物理实现。
set -euo pipefail
cd "$(dirname "$0")"
export LC_ALL=C PYTHONUTF8=1 PYTHONDONTWRITEBYTECODE=1
python3 -B pairing/check.py
python3 -B candidates/wide/layout.py
python3 -B kem/fifo.py --check
python3 -B compare.py
python3 -B system.py
python3 -B report.py
python3 -B dashboard.py
