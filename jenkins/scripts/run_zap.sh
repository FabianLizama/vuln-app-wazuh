#!/bin/bash
TARGET_URL=$1
SCAN_ID=$2

NET_NAME=$(docker network ls --filter name=app-network -q | head -n 1)

# Limpiar posibles restos anteriores y asegurar permisos
touch "zap_report_${SCAN_ID}.html" "zap_report_${SCAN_ID}.json"
chmod 777 "zap_report_${SCAN_ID}.html" "zap_report_${SCAN_ID}.json"

echo "Verificando conexión con el host de la API..."
docker run --rm --network "$NET_NAME" alpine sh -c "until ping -c 1 api; do echo esperando a la api...; sleep 2; done"

docker run --rm \
  --user root \
  --network "$NET_NAME" \
  -v $(pwd):/zap/wrk:rw \
  ghcr.io/zaproxy/zaproxy:stable \
  zap-api-scan.py \
  -t "$TARGET_URL" \
  -f openapi \
  -r "zap_report_${SCAN_ID}.html" \
  -J "zap_report_${SCAN_ID}.json" \
  -I

echo "Reporte generado exitosamente."