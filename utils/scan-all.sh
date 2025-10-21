#!/usr/bin/env bash
set -euo pipefail

if [[ $# -eq 0 ]]; then
  echo "Usage: $0 <url>" >&2
  exit 1
fi

url="$1"

tmpfile=$(mktemp)
trap 'rm -f "$tmpfile"' EXIT

curl -sS -L "$url" >"$tmpfile"

scan_attribute() {
  local label="$1"       # Friendly section header printed before values
  local xpath="$2"       # XPath expression selecting attribute nodes to extract
  local pattern="$3"     # sed pattern turning attribute XML into plain lines

  echo "$label"          # Show which category (links/images) the scan covers

  set +e                  # Temporarily disable exit-on-error to inspect status code
  local raw               # Holds raw XPath output returned by xmllint
  raw=$(xmllint --html --xpath "$xpath" "$tmpfile" 2>/dev/null)  # Extract attributes from cached HTML
  local status=$?         # Capture xmllint exit status for success/failure detection, 
                          # $? is a special variable that holds the exit status (or return code) of the LAST COMMAND that was executed.
  set -e                  # Restore strict error handling once status is recorded

  if [[ $status -ne 0 || -z "$raw" ]]; then   # No matches or extraction failure yields a placeholder message, "-z string" returns True if the length of string is zero.
    echo "(none)"
  else
    sed -E "$pattern" <<<"$raw" | sed '/^$/d'   # Normalize attribute values into newline-separated list
  fi

  echo                   # Blank line to keep sections visually separated
}

scan_attribute "Links:" "//a/@href" 's/href="([^"]*)"/\1\n/g'
scan_attribute "Images:" "//img/@src" 's/src="([^"]*)"/\1\n/g'
