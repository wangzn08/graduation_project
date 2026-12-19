#!/usr/bin/env bash
# 第33轮。从测试输入和工具日志独立复核，不在此处重新执行布局布线。
set -euo pipefail
cd "$(dirname "$0")"
export LC_ALL=C PYTHONUTF8=1 PYTHONDONTWRITEBYTECODE=1 HQC33_BUILD=physical
if [[ -d evidence ]]; then sha256sum --quiet -c SHA256SUMS; fi
python3 -B verify.py
python3 -B kat/reference.py
python3 -B kat/summarize.py
python3 -B kat/parallel.py
python3 -B memory/check.py
python3 -B profile/check.py
python3 -B overlap/check.py
python3 -B physical/gate.py
python3 -B physical/check.py
HQC33_BUILD=parallel python3 -B physical/gate.py
HQC33_BUILD=parallel python3 -B physical/check.py
