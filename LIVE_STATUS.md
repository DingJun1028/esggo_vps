# ESGGO VPS — Live Status

## 線上網址
- ESGGO app：https://esggo.co
- 墾趣官網：https://ftg.esggo.co

## VPS 狀態（2026-07-23）
- IP：161.118.252.147 (Ubuntu 24.04 aarch64)
- nginx：active，443 終止 TLS，routing `/` + `/ftg/` + `/api/`
- ESGGO app：host-based next-server (v16.2.10) on port 3000，systemd `esggo-app.service` stable 12h+
- Gateway：`omniagent-gateway` container  rebuilt + running，port 8642，缺 secrets 待補
- Redis：`healthy`
- Certbot：`/etc/letsencrypt/live/esggo.co/` 到期 2026-10-20

## Cloudflare（待手動）
- Token 有效：Zone:DNS:Edit ✅
- DNS：A `@` → 161.118.252.147 ✅；CNAME `www` + `ftg` → `esggo.co` ✅
- SSL mode：Full (strict)（由 Dashboard 設定）
- 待處理：Page Rules 衝突 redirect loop（見上方步驟）

## GitHub
- `DingJun1028/esggo-learning-center` — main `b3ac921`（firestore smoke + shared type sync CI）
- `DingJun1028/ftg-tours-website` — master `21077b4`（SEO hreflang/json-ld）
- `DingJun1028/esggo` — main（shared type sync generator）
