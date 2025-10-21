#!/usr/bin/env bash
set -euo pipefail


scan_link() {
  local url="$1"
  echo "Scanning: $url"
  curl -sS -L "$url" \
  | xmllint --html --xpath '//a/@href' - 2>/dev/null \
  | sed -E 's/href="([^"]*)"/\1\n/g' \
  | sed '/^$/d'
}

if [[ $# -eq 0 ]]; then
  echo "Usage: $0 <url>"
  exit 1
fi

scan_link "$1"
