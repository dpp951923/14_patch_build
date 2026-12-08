#!/usr/bin/env bash
# 本地/CI 通用构建脚本：macOS 直接用；Linux 需先装 theos + llvm + ldid
set -euo pipefail

: "${THEOS:?请先 export THEOS=/path/to/theos}"
export PATH="$THEOS/bin:/opt/homebrew/opt/ldid/bin:/usr/local/opt/ldid/bin:$PATH"

echo "== Theos: $THEOS"
command -v ldid >/dev/null || { echo "缺 ldid: brew install ldid"; exit 1; }

make clean || true
make package FINALPACKAGE=1 DEBUG=0 -j"$( (sysctl -n hw.ncpu 2>/dev/null || nproc) )"

echo "== 产物:"
ls -la packages/*.deb
echo "== 包结构:"
dpkg -c packages/*.deb 2>/dev/null || {
  TMP=$(mktemp -d); cd "$TMP"; ar x "$OLDPWD"/packages/*.deb; tar -tf data.tar.*
}
