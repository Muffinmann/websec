#! /usr/bin/env bash

# Web Security Academy / Server-side vulnerabilities / OS Command Injection
set -euo pipefail

base_url="https://0a35006603f091eb8262a69d00690022.web-security-academy.net"
upload_url="$base_url/product/stock"
cookie_file=$(mktemp)
rm -f "$cookie_file"
