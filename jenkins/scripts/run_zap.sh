#!/bin/bash
set -e

TARGET_URL=$1
SCAN_ID=$2

echo "ZAP scan → reports/"

NET_NAME=$(docker inspect -f '{{range $k, $v := .NetworkSettings.Networks}}{{$k}}{{end}}' \
  $(docker ps -aqf "name=-api-"))

# Limpieza
rm -f reports/zap_report_${SCAN_ID}.html reports/zap_report_${SCAN_ID}.json

docker run --rm \
  --network "$NET_NAME" \
  -v "$(pwd)/reports:/zap/wrk" \
  ghcr.io/zaproxy/zaproxy:stable \
  zap-api-scan.py \
    -t "$TARGET_URL" \
    -f openapi \
    -r /zap/wrk/zap_report_${SCAN_ID}.html \
    -J /zap/wrk/zap_report_${SCAN_ID}.json \
    -I

ls -lh reports/zap_report_${SCAN_ID}.*
