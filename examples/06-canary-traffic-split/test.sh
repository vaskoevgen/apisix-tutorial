#!/usr/bin/env bash
source "$(dirname "$0")/../../scripts/lib.sh"
settle
all_v2=yes
for _ in $(seq 1 10); do
  [[ "$(curl -s "$GATEWAY/canary" -H 'x-canary: true')" == *web-v2* ]] || all_v2=no
done
expect "x-canary: true always routes to v2" yes "$all_v2"
v1=0; v2=0
for _ in $(seq 1 50); do
  case "$(curl -s "$GATEWAY/canary")" in *web-v1*) v1=$((v1+1));; *web-v2*) v2=$((v2+1));; esac
done
echo "  without the header, web-v1: $v1  web-v2: $v2  (expected roughly 40 / 10)"
expect "most traffic stays on v1, some reaches v2" yes "$(yesno test "$v1" -gt "$v2" -a "$v2" -gt 0)"
finish
