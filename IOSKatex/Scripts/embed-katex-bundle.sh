#!/bin/bash
# 将 KaTeX 资源按目录结构复制到 App Bundle，保证 CSS 中 fonts/ 路径可用。

set -euo pipefail

KATEX_SRC="${SRCROOT}/IOSKatex/KaTeX"
KATEX_DST="${TARGET_BUILD_DIR}/${UNLOCALIZED_RESOURCES_FOLDER_PATH}/KaTeX"

if [[ ! -d "$KATEX_SRC" ]]; then
    echo "error: KaTeX 源目录不存在: $KATEX_SRC" >&2
    exit 1
fi

rm -rf "$KATEX_DST"
mkdir -p "$KATEX_DST/fonts"

cp "$KATEX_SRC/katex.min.js" "$KATEX_DST/"
cp "$KATEX_SRC/katex.min.css" "$KATEX_DST/"
cp "$KATEX_SRC/katex-template.html" "$KATEX_DST/"

if [[ -f "$KATEX_SRC/auto-render.min.js" ]]; then
    cp "$KATEX_SRC/auto-render.min.js" "$KATEX_DST/"
fi

cp "$KATEX_SRC/fonts/"* "$KATEX_DST/fonts/"

echo "Copied KaTeX resources to $KATEX_DST"
