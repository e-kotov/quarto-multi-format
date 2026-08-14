#!/usr/bin/env bash
# Helper script to render Quarto multi-format paper cleanly
set -e

# Unset proxy env vars that may interfere with Pandoc/Haskell HTTP client
unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY

TARGET="${1:-all}"

echo "========================================================"
echo " Quarto Multi-Format Academic Rendering Pipeline"
echo " Target: ${TARGET}"
echo "========================================================"

if [ "$TARGET" = "all" ]; then
    quarto render paper.qmd
else
    quarto render paper.qmd --to "$TARGET"
fi

echo ""
echo "Compilation complete! Generated artifacts:"
ls -lh paper.pdf paper.docx paper.html paper.md 2>/dev/null || true
