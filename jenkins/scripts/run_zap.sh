#!/bin/bash
TARGET_URL=$1
SCAN_ID=$2

NET_NAME=$(docker network ls --filter name=app-network -q | head -n 1)

# Crear archivos vacíos para que no haya problemas de dueño después
touch "zap_report_${SCAN_ID}.html" "zap_report_${SCAN_ID}.json"
chmod 777 "zap_report_${SCAN_ID}.html" "zap_report_${SCAN_ID}.json"

echo "Escaneando $TARGET_URL en red $NET_NAME..."

docker run --rm \
  --user root \
  --network "$NET_NAME" \
  -v $(pwd):/zap/wrk:rw \
  ghcr.io/zaproxy/zaproxy:stable \
  zap-baseline.py \
  -t "$TARGET_URL" \
  -r "/zap/wrk/zap_report_${SCAN_ID}.html" \
  -J "/zap/wrk/zap_report_${SCAN_ID}.json" \
  -I

echo "Cambiando permisos del reporte..."
# Ahora el chown no fallará porque los archivos existen
chmod 644 zap_report_${SCAN_ID}.*