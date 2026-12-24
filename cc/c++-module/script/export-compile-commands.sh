#!/bin/sh

dir=${1:-$(pwd -W)/build}
std=${2:-false}

std=""
if [ "$std" = "true" ]; then
  path=$(cd "$(./script/find-compile-include.sh)" && pwd -W)
  std='{
"directory":"'$dir'",
"command":"$cmd -fmodule-only -c '$path'/bits/std.cc",
"file":"'$path'/bits/std.cc"
},
{
"directory":"'$dir'",
"command":"$cmd -fmodule-only -c '$path'/bits/std.compat.cc",
"file":"'$path'/bits/std.compat.cc"
}'
fi

make -n -B | awk -v dir="$dir" -v std="$std" '
BEGIN { print "[" }
/^(gcc|g\+\+|clang|clang\+\+|cl) / {
  if ($0 ~ /\.o .*\.o/ || $0 ~ / -o .*\.(exe|out)/) next
  file="";
  for(i=NF;i>=1;i--) if($i~/\.(c|cc|cpp|cppm|cxx)$/ && $i!~/^-/){file=$i;break}
  if(file=="") next
  cmd=$0; gsub(/"/,"\\\"",cmd)
  printf "{\n\"directory\":\"'$dir'\",\n\"command\":\"%s\",\n\"file\":\"%s\"\n},\n", cmd, file
}
END {
  if(std!="") {
    gsub(/__CMD__/,cmd,std)
    if(count) printf ","
    printf "%s",std
  }
  print "]"
}' > "$dir/compile_commands.json"
