#!/bin/bash
set -e

TARGET_URL=$1
SCAN_ID=$2

REPORT_DIR="$(pwd)/reports"
mkdir -p "$REPORT_DIR"

echo "Ejecutando OWASP ZAP contra: $TARGET_URL"
echo "Reportes en: $REPORT_DIR"

# Limpiar reportes previos
rm -f "$REPORT_DIR/zap_report_${SCAN_ID}.html" "$REPORT_DIR/zap_report_${SCAN_ID}.json" || true

# Identificar red del contenedor API
CONTAINER_ID=$(docker ps -aqf "name=-api-")
NET_NAME=$(docker inspect -f '{{range $k, $v := .NetworkSettings.Networks}}{{$k}}{{end}}' "$CONTAINER_ID")

# Ejecutar ZAP
docker run --rm \
  --user root \
  --network "$NET_NAME" \
  -v "$REPORT_DIR":/zap/wrk:rw \
  ghcr.io/zaproxy/zaproxy:stable \
  zap-baseline.py \
    -t "$TARGET_URL" \
    -r /zap/wrk/zap_report_${SCAN_ID}.html \
    -J /zap/wrk/zap_report_${SCAN_ID}.json \
    -I

# Verificar reportes
echo "Reportes generados:"
ls -lh "$REPORT_DIR/zap_report_${SCAN_ID}.*"
