#!/bin/bash
TARGET_URL=$1
SCAN_ID=$2

NET_NAME=$(docker network ls --filter name=app-network -q | head -n 1)

# Creamos el archivo antes para asegurar que exista y sea escribible
touch "zap_report_${SCAN_ID}.html" "zap_report_${SCAN_ID}.json"
chmod 777 "zap_report_${SCAN_ID}.html" "zap_report_${SCAN_ID}.json"
chmod 777 $(pwd)

docker run --rm \
  --user root \
  --network "$NET_NAME" \
  -v $(pwd):/zap/wrk:rw \
  ghcr.io/zaproxy/zaproxy:stable \
  zap-baseline.py \
  -t "$TARGET_URL" \
  -r "zap_report_${SCAN_ID}.html" \
  -J "zap_report_${SCAN_ID}.json" \
  -I