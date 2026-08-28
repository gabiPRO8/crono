#!/usr/bin/env bash
# Llama al workforce ingest-sync publicado en Timbal (no scrapea desde GitHub).
set -euo pipefail

BASE="${TIMBAL_API_BASE_URL:-https://api.timbal.ai}"
ORG="${TIMBAL_ORG_ID:?TIMBAL_ORG_ID required}"
PROJECT="${TIMBAL_PROJECT_ID:?TIMBAL_PROJECT_ID required}"
REV="${TIMBAL_PROJECT_REV:-main}"
KEY="${TIMBAL_API_KEY:?TIMBAL_API_KEY required}"
TIMEOUT="${INGEST_TIMEOUT_SEC:-180}"

URL="${BASE}/orgs/${ORG}/projects/${PROJECT}/workforce/ingest-sync/run?rev=${REV}"

echo "POST ${URL}"
BODY="$(mktemp)"
trap 'rm -f "$BODY"' EXIT

HTTP="$(curl -sS -o "$BODY" -w "%{http_code}" --max-time "$TIMEOUT" \
  -X POST "$URL" \
  -H "Authorization: Bearer ${KEY}" \
  -H "Content-Type: application/json" \
  -H "Accept: application/json" \
  -d "{}")"

python3 - "$HTTP" "$BODY" <<'PY'
import json, sys
http, path = int(sys.argv[1]), sys.argv[2]
raw = open(path, encoding="utf-8").read()
if http >= 400:
    print(raw[:2000])
    sys.exit(f"HTTP {http}")
try:
    data = json.loads(raw)
except json.JSONDecodeError:
    print(raw[:2000])
    sys.exit("respuesta no JSON")
status = data.get("status") or {}
code = status.get("code") if isinstance(status, dict) else status
err = data.get("error")
print(json.dumps({"http": http, "status": status, "path": data.get("path"), "run_id": data.get("run_id")}, ensure_ascii=False))
if err or code not in (None, "success", "ok"):
    print(json.dumps(data.get("output") or err or status, default=str, ensure_ascii=False)[:3000])
    sys.exit(f"ingest-sync falló: {code or err}")
print("ingest-sync ok")
PY

if [ -n "${TIMBAL_APP_URL:-}" ]; then
  APP="${TIMBAL_APP_URL%/}"
  echo "GET ${APP}/api/scout/sync"
  curl -sS --max-time 30 \
    -H "Authorization: Bearer ${KEY}" \
    -H "Accept: application/json" \
    "${APP}/api/scout/sync" || echo "scout-sync: aviso (la ingesta SQL ya corrió)"
fi
