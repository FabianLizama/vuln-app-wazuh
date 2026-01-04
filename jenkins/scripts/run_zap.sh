#!/bin/bash
TARGET_URL=$1
SCAN_ID=$2

# 1. Identificar red y limpiar restos de ejecuciones fallidas
CONTAINER_ID=$(docker ps -aqf "name=-api-")
NET_NAME=$(docker inspect -f '{{range $k, $v := .NetworkSettings.Networks}}{{$k}}{{end}}' "$CONTAINER_ID")
ZAP_CONTAINER_NAME="zap_scanner_${SCAN_ID}"

# Borramos archivos locales de 0 bytes para evitar confusiones
rm -f "zap_report_${SCAN_ID}.html" "zap_report_${SCAN_ID}.json"
docker rm -f "${ZAP_CONTAINER_NAME}" 2>/dev/null || true

echo "Iniciando escaneo en contenedor aislado..."

# 2. Ejecutar ZAP SIN VOLUMEN (-v). Escribirá en su propia carpeta /zap/
docker run --name "${ZAP_CONTAINER_NAME}" \
  --network "$NET_NAME" \
  ghcr.io/zaproxy/zaproxy:stable \
  zap-api-scan.py \
  -t "$TARGET_URL" \
  -f openapi \
  -r "zap_report.html" \
  -J "zap_report.json" \
  -I

# 3. EXTRAER los archivos desde el contenedor al host
# Esto funciona siempre en Windows porque es una copia directa, no un montaje
echo "Extrayendo reportes del contenedor..."
docker cp "${ZAP_CONTAINER_NAME}:/zap/zap_report.html" "./zap_report_${SCAN_ID}.html"
docker cp "${ZAP_CONTAINER_NAME}:/zap/zap_report.json" "./zap_report_${SCAN_ID}.json"

# 4. Limpieza final
docker rm "${ZAP_CONTAINER_NAME}"

echo "Reporte extraído correctamente: zap_report_${SCAN_ID}.html"