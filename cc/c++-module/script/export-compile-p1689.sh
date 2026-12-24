#!/bin/bash

root=$(pwd -W)
ext="${1:-.pcm}"
dir="${2:-$root/build}"
outputDir="$dir/debug"
dd="$outputDir/compile_deps.d"
djson="$dir/compile_deps.json"
cjson="$dir/compile_commands.json"

if [ ! -f $cjson ]; then
  echo "$cjson does not exist"
  exit 1
fi

if [ "$cjson" -nt "$djson" ]; then
  clang-scan-deps -format=p1689 -compilation-database $cjson > $djson
fi

jq -r '
.rules as $rules
| reduce $rules[] as $r ({}; . + {($r.provides[0]["logical-name"]): $r["primary-output"]}) as $nameMap
| $rules[]
| select(.requires | length > 0)
| "\(.["primary-output"]):\\\n \(.requires | map($nameMap[.["logical-name"]]) | join("\\\n "))"
' $djson > $dd
