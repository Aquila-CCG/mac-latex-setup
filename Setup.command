#!/bin/bash
script_dir="$(cd "$(dirname "$0")" && pwd)" || exit 1
/bin/bash "$script_dir/scripts/setup.sh" "$@"
result=$?
if [[ -t 0 ]]; then
  printf '\n按回车关闭窗口。'
  read -r _
fi
exit "$result"
