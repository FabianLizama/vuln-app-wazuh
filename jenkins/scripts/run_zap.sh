#!/bin/bash
TARGET_URL=$1
SCAN_ID=$2

NET_NAME=$(docker network ls --filter name=app-network -q | head -n 1)

if [ -z "$NET_NAME" ]; then
    echo "Error: No se encontró la red app-network"
    exit 1
fi

echo "Usando red: $NET_NAME"
chmod 777 $(pwd)

docker run --rm \
  --network "$NET_NAME" \
  -v $(pwd):/zap/wrk:rw \
  ghcr.io/zaproxy/zaproxy:stable \
  zap-baseline.py \
  -t "$TARGET_URL" \
  -r "zap_report_${SCAN_ID}.html" \
  -J "zap_report_${SCAN_ID}.json" \
  -I