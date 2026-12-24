# 05: Rate limiting

**What you learn:** protecting a backend with `limit-count`, and how a limit is keyed.

## Run
```bash
make example N=5
for i in $(seq 5); do curl -s -o /dev/null -D - http://127.0.0.1:9080/limited | grep -Ei '^(HTTP|X-RateLimit)'; done
```
The `X-RateLimit-Limit`, `-Remaining` and `-Reset` headers count down, then you get a `429`.

## The three limiting plugins
| plugin        | what it limits                  | algorithm    |
|---------------|---------------------------------|--------------|
| `limit-count` | N requests per time window      | fixed window |
| `limit-req`   | request **rate** (req/s), burst | leaky bucket |
| `limit-conn`  | concurrent connections          | counter      |

## Things to try
- `"key_type": "var", "key": "consumer_name"`: limit per authenticated user (combine with example 04).
- `"key_type": "var_combination", "key": "$remote_addr $http_user_agent"`.
- Limit counters are per route. To share one budget across several routes, give them the same `"group"`.
