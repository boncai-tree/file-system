#!/usr/bin/env bash
set -ou pipefail

exit_code=0

for file in $(git grep -Il '' | grep -E '\.(bash|sh)$'); do
  diff=$(shfmt -d -i 2 -ci "$file")
  if [[ -n "$diff" ]]; then
    exit_code=1
    echo "$diff"
  fi
done

exit "$exit_code"
