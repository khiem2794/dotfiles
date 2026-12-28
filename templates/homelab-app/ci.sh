#!/usr/bin/env bash
set -euo pipefail

PORT=18080 node apps/node-webapi/server.js &
trap "kill $!" EXIT
curl -fsS --retry 10 --retry-delay 1 --retry-connrefused http://127.0.0.1:18080/healthz
