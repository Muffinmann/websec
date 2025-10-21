#!/usr/bin/env bash
set -euo pipefail

cookie_file=$(mktemp)

# Get the csrf token
get_csrf() {
  local src="${1:--}" # if no arg, read from stdin, ":-" means to use the fallback value
  local result=$(xmllint --html --xpath 'string(//input[@name="csrf"]/@value)' "$src" 2>/dev/null)
  echo "$result"
  echo "using csrf token:$result" >&2
}

login() {
  local login_url="$1" 
  local csrf_token=$(curl -sS -L -b "$cookie_file" -c "$cookie_file" $login_url | get_csrf)
  result=$(curl -sS -L \
            -b "$cookie_file" -c "$cookie_file" \
            -d "csrf=$csrf_token&username=$2&password=$3" "$login_url"
          )
  echo "$result"
}

login "$@"
