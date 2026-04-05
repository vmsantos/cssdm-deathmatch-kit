#!/usr/bin/env bash
set -euo pipefail

out="${1:-dist}"
rm -rf "$out"
mkdir -p "$out"
cp -a package/. "$out"/

echo "Packaged CSSDM files into $out"
