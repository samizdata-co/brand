#!/usr/bin/env sh
# Render the CV in English and Romanian to cv/output/.
# Uses typst if it's installed, otherwise the copy bundled with Quarto.
set -eu
cd "$(dirname "$0")"

if command -v typst >/dev/null 2>&1; then
  typst="typst"
else
  typst="quarto typst"
fi

mkdir -p output
for lang in en ro; do
  suffix=$([ "$lang" = en ] && echo "" || echo "-RO")
  $typst compile --root .. --font-path fonts --ignore-system-fonts \
    --input lang="$lang" cv.typ "output/Nicu-Calcea-CV$suffix.pdf"
  echo "output/Nicu-Calcea-CV$suffix.pdf"
done
