#!/bin/bash
# Smoke test from OUTSIDE (run on your Mac):  bash smoke-test-remote.sh 34.27.198.247
HOST="${1:?usage: bash smoke-test-remote.sh <VM external IP>}"
PASS=0; FAIL=0
check() {
  local name="$1"; shift
  if "$@" &>/dev/null; then echo "  PASS  $name"; PASS=$((PASS+1))
  else                      echo "  FAIL  $name"; FAIL=$((FAIL+1)); fi
}

echo "== Testing $HOST through the cloud firewall"
check "port 22 (ssh) is open for me"      nc -z -G 5 "$HOST" 22
check "port 8080 (app) is open for me"    curl -s --max-time 5 -o /dev/null "http://$HOST:8080"
check "API answers with JSON"             bash -c "curl -s --max-time 5 http://$HOST:8080/api/items | grep -q '\"name\"'"
check "port 5432 (postgres) is CLOSED"    bash -c "! nc -z -G 3 $HOST 5432"

echo
echo "Result: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
