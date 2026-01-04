#!/bin/bash
TARGET_URL=$1
SCAN_ID=$2

NET_NAME=$(docker inspect -f '{{range $k, $v := .NetworkSettings.Networks}}{{$k}}{{end}}' api)

if [ -z "$NET_NAME" ]; then
    echo "ERROR: No se encontró la red del contenedor 'api'. ¿Está el contenedor corriendo?"
    exit 1
fi

echo "Usando red detectada: $NET_NAME"

touch "zap_report_${SCAN_ID}.html" "zap_report_${SCAN_ID}.json"
chmod 777 "zap_report_${SCAN_ID}.html" "zap_report_${SCAN_ID}.json"

echo "Esperando a que la API en $TARGET_URL esté lista..."
docker run --rm --network "$NET_NAME" ghcr.io/zaproxy/zaproxy:stable \
  sh -c "until curl -sSf $TARGET_URL > /dev/null; do echo '.'; sleep 2; done"

# 4. Ejecutar el escaneo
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