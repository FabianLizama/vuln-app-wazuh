#!/bin/bash
set -e

TARGET_URL=$1
SCAN_ID=$2

WORKDIR="$(pwd)"

echo "Workspace real: $WORKDIR"

CONTAINER_ID=$(docker ps -aqf "name=-api-")
NET_NAME=$(docker inspect -f '{{range $k, $v := .NetworkSettings.Networks}}{{$k}}{{end}}' "$CONTAINER_ID")

# Limpieza real
rm -f "$WORKDIR/zap_report_${SCAN_ID}.html" "$WORKDIR/zap_report_${SCAN_ID}.json"

docker run --rm \
  --user root \
  --network "$NET_NAME" \
  -v "$WORKDIR:/zap/wrk" \
  -w /zap/wrk \
  ghcr.io/zaproxy/zaproxy:stable \
  zap-api-scan.py \
    -t "$TARGET_URL" \
    -f openapi \
    -r "/zap/wrk/zap_report_${SCAN_ID}.html" \
    -J "/zap/wrk/zap_report_${SCAN_ID}.json" \
    -I

chmod 666 "$WORKDIR"/zap_report_${SCAN_ID}.* || true

echo "✔ Reportes ZAP generados"
ls -lh "$WORKDIR"/zap_report_${SCAN_ID}.*
