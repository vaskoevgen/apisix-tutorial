# 04: Authentication with key-auth and consumers

**What you learn:** **Consumers**, authentication plugins, and authorization with `consumer-restriction`.

```
request + "apikey: alice-secret-key"
  └▶ key-auth: which consumer owns this key?       → alice   (unknown key → 401)
     └▶ consumer-restriction: is alice allowed?   → yes     (bob → 403)
        └▶ proxy to httpbin, with the key stripped (hide_credentials)
```

## Run
```bash
make example N=4
curl -i http://127.0.0.1:9080/secure/headers                                # 401
curl -i http://127.0.0.1:9080/secure/headers -H 'apikey: alice-secret-key'  # 200
curl -i http://127.0.0.1:9080/secure/headers -H 'apikey: bob-secret-key'    # 403
```
In the 200 response, look for `X-Consumer-Username`: APISIX tells the upstream who the caller is.

## Key ideas
- Plugins configured **on a consumer** (for example a per-user `limit-count`) are merged into the route's plugins once that consumer is identified.
- `jwt-auth`, `basic-auth` and `hmac-auth` can also identify an APISIX Consumer. `openid-connect` authenticates through an external identity provider. You need a separate identity mapping to use the Consumer whitelist with it.
- APISIX 3.21 supports several keys per Consumer. Use `PUT /apisix/admin/consumers/{username}/credentials/{credential_id}` to create each credential.
