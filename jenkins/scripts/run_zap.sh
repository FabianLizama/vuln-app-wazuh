#!/bin/bash
TARGET_URL=$1
SCAN_ID=$2

CONTAINER_ID=$(docker ps -aqf "name=-api-")
NET_NAME=$(docker inspect -f '{{range $k, $v := .NetworkSettings.Networks}}{{$k}}{{end}}' "$CONTAINER_ID")

# 1. Limpiar archivos viejos de 0 bytes si existen
rm -f "zap_report_${SCAN_ID}.html" "zap_report_${SCAN_ID}.json"

echo "Iniciando escaneo ZAP..."

# 2. Ejecutar ZAP SIN MONTAJE DE VOLUMEN (escribirá en su memoria interna)
# Le ponemos un nombre al contenedor para poder sacarle el archivo después
docker run --name "zap_scanner_${SCAN_ID}" \
  --network "$NET_NAME" \
  ghcr.io/zaproxy/zaproxy:stable \
  zap-api-scan.py \
  -t "$TARGET_URL" \
  -f openapi \
  -r "zap_report.html" \
  -J "zap_report.json" \
  -I

# 3. EXTRAER los archivos del contenedor hacia tu carpeta (esto salta los bloqueos de permisos)
docker cp "zap_scanner_${SCAN_ID}:/zap/zap_report.html" "./zap_report_${SCAN_ID}.html"
docker cp "zap_scanner_${SCAN_ID}:/zap/zap_report.json" "./zap_report_${SCAN_ID}.json"

# 4. Limpiar el contenedor temporal
docker rm "zap_scanner_${SCAN_ID}"

echo "Reporte extraído con éxito."