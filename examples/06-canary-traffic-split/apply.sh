#!/usr/bin/env bash
source "$(dirname "$0")/../../scripts/lib.sh"

admin PUT /upstreams/web-v1 <<'JSON'
{ "name": "web-v1", "type": "roundrobin", "nodes": { "web-v1:5678": 1 } }
JSON
admin PUT /upstreams/web-v2 <<'JSON'
{ "name": "web-v2", "type": "roundrobin", "nodes": { "web-v2:5678": 1 } }
JSON

# Rules are checked in order; the first one whose "match" passes wins.
#   rule 1: testers who send "x-canary: true" always get v2
#   rule 2: everyone else is split 20% v2 / 80% the route's own upstream (v1)
#           (a weighted_upstream with no upstream_id means "the route's own upstream")
admin PUT /routes/06-canary <<'JSON'
{
  "name": "06-canary",
  "uri": "/canary",
  "upstream_id": "web-v1",
  "plugins": {
    "traffic-split": {
      "rules": [
        {
          "match": [ { "vars": [ ["http_x_canary", "==", "true"] ] } ],
          "weighted_upstreams": [ { "upstream_id": "web-v2", "weight": 1 } ]
        },
        {
          "weighted_upstreams": [
            { "upstream_id": "web-v2", "weight": 1 },
            { "weight": 4 }
          ]
        }
      ]
    }
  }
}
JSON
