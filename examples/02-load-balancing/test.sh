#!/usr/bin/env bash
source "$(dirname "$0")/../../scripts/lib.sh"

wait_until "GET /lb" has_status 200 "$GATEWAY/lb"
check_distribution "$GATEWAY/lb" 75
finish
