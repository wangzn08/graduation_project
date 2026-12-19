#!/usr/bin/env bash
# 三档整机固定使用第 36 轮 ahead 与 solo2 共用的六库双路乘法器。
# 参数为包含 rtl/sources.f 的设计根目录，默认核对第 36 轮发布源码。
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
if (( $# > 1 )); then
    echo "usage: bash $0 [design-root]" >&2
    exit 2
fi
cd "${1:-$here/thirtysixth}"
manifest="$here/multiplier.sha256"
diff -u <(awk '{print $2}' "$manifest") <(grep '^rtl/shared/multiplier/' rtl/sources.f)
sha256sum -c "$manifest"
