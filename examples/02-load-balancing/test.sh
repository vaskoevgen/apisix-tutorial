#!/usr/bin/env bash
source "$(dirname "$0")/../../scripts/lib.sh"
settle
v1=0; v2=0
for _ in $(seq 1 40); do
  case "$(curl -s "$GATEWAY/lb")" in
    *web-v1*) v1=$((v1+1)) ;;
    *web-v2*) v2=$((v2+1)) ;;
  esac
done
echo "  web-v1: $v1  web-v2: $v2  (expected roughly 30 / 10)"
expect "both nodes received traffic" yes "$(yesno test "$v1" -gt 0 -a "$v2" -gt 0)"
expect "web-v1 got the larger share" yes "$(yesno test "$v1" -gt "$v2")"
finish
