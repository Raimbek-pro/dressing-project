#!/bin/bash
# Smoke test for dressing-db. Run ON THE VM:  bash smoke-test.sh
PASS=0; FAIL=0
check() {
  local name="$1"; shift
  if "$@" &>/dev/null; then echo "  PASS  $name"; PASS=$((PASS+1))
  else                      echo "  FAIL  $name"; FAIL=$((FAIL+1)); fi
}

echo "== 1. Packages"
check "htop installed (default repo)"     htop --version
check "atop installed (default repo)"     command -v atop
check "httpie installed (new repo)"       http --version
check "cmatrix installed (from source)"   command -v cmatrix

echo "== 2. Services"
check "ssh is running"                    systemctl is-active --quiet ssh
check "docker is running"                 systemctl is-active --quiet docker
check "dressing starts at boot"           systemctl is-enabled --quiet dressing
check "dressing is active"                systemctl is-active --quiet dressing
check "3 containers are up"               bash -c '[ "$(docker ps -q | wc -l)" -ge 3 ]'

echo "== 3. Network"
check "port 22 (ssh) is listening"        bash -c 'ss -tln | grep -q ":22 "'
check "port 8080 (app) is listening"      bash -c 'ss -tln | grep -q ":8080 "'
check "DNS works"                         getent hosts github.com
check "internet is reachable"             curl -s --max-time 5 -o /dev/null https://deb.debian.org

echo "== 4. Application"
check "frontend page is served"           bash -c 'curl -s localhost:8080 | grep -q Dressing'
check "GET /api/items returns 200"        bash -c '[ "$(curl -s -o /dev/null -w "%{http_code}" localhost:8080/api/items)" = 200 ]'
ID=$(curl -s -X POST -H 'Content-Type: application/json' -d '{"name":"smoke-test"}' \
     localhost:8080/api/items | grep -o '"id":[0-9]*' | cut -d: -f2)
check "POST /api/items creates an item"   test -n "$ID"
check "DELETE /api/items/$ID removes it"  bash -c "[ \"\$(curl -s -o /dev/null -w '%{http_code}' -X DELETE localhost:8080/api/items/$ID)\" = 204 ]"

echo
echo "Result: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
