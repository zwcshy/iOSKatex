#!/bin/bash
# 从 KaTeX 前端库复制 dist 资源到 iOS 工程。
# 用法:
#   ./Scripts/copy-katex-assets.sh           # 从 npm 下载 0.17.0
#   ./Scripts/copy-katex-assets.sh --local   # 从 KaTeX-main/dist 复制（需先 build）

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
TARGET_DIR="$ROOT_DIR/IOSKatex/KaTeX"
KATEX_VERSION="0.17.0"

mkdir -p "$TARGET_DIR/fonts"

copy_dist() {
    local dist_dir="$1"
    cp "$dist_dir/katex.min.js" "$TARGET_DIR/"
    # Xcode 同步资源组会扁平化目录，修正 CSS 中的 fonts/ 前缀。
    sed 's|url(fonts/|url(|g' "$dist_dir/katex.min.css" > "$TARGET_DIR/katex.min.css"
    cp "$dist_dir/contrib/auto-render.min.js" "$TARGET_DIR/" 2>/dev/null || true
    cp "$dist_dir/contrib/mhchem.min.js" "$TARGET_DIR/" 2>/dev/null || true
    cp "$dist_dir/fonts/"* "$TARGET_DIR/fonts/"
    echo "已复制 KaTeX $KATEX_VERSION 资源到 $TARGET_DIR"
    echo "  - katex.min.js / katex.min.css (已修正字体路径)"
    echo "  - mhchem.min.js"
    echo "  - fonts/ ($(ls "$TARGET_DIR/fonts" | wc -l | tr -d ' ') 个文件)"
}

if [[ "${1:-}" == "--local" ]]; then
    LOCAL_DIST="$ROOT_DIR/KaTeX-main/dist"
    if [[ ! -d "$LOCAL_DIST" ]]; then
        echo "错误: $LOCAL_DIST 不存在，请先在 KaTeX-main 目录执行 pnpm build"
        exit 1
    fi
    copy_dist "$LOCAL_DIST"
else
    TMP_DIR="$(mktemp -d)"
    trap 'rm -rf "$TMP_DIR"' EXIT
    cd "$TMP_DIR"
    npm pack "katex@${KATEX_VERSION}" --silent
    tar -xzf "katex-${KATEX_VERSION}.tgz"
    copy_dist "$TMP_DIR/package/dist"
fi
