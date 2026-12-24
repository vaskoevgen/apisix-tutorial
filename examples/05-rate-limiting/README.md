# 05: Rate limiting

**What you learn:** protecting a backend with `limit-count`, and how a limit is keyed.

## Run
```bash
make example N=5
sleep 11  # the test's recovery request used one slot in a new 10-second window
for i in $(seq 5); do curl -s -o /dev/null -D - http://127.0.0.1:9080/limited | grep -Ei '^(HTTP|X-RateLimit)'; done
```
Expect three `200` responses and two `429` responses. `X-RateLimit-Limit` stays at 3.
`X-RateLimit-Remaining` falls to zero and `X-RateLimit-Reset` shows the seconds left in the window.
Requests from the same client IP share this quota. Let the test finish before trying the loop.

## The three limiting plugins
| plugin        | what it limits                  | algorithm    |
|---------------|---------------------------------|--------------|
| `limit-count` | N requests per time window      | fixed window (default here) or sliding window |
| `limit-req`   | request **rate** (req/s), burst | leaky bucket |
| `limit-conn`  | concurrent connections          | counter      |

## Things to try
- `"key_type": "var", "key": "consumer_name"`: limit per authenticated user (combine with example 04).
- `"key_type": "var_combination", "key": "$remote_addr $http_user_agent"`.
- Here the counter is scoped to the route. To share a budget across routes, use the same `"group"` and identical `limit-count` settings.
