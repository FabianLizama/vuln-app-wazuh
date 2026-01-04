#!/bin/bash
TARGET_URL=$1
SCAN_ID=$2

# 1. Buscar contenedor y red
CONTAINER_ID=$(docker ps -aqf "name=-api-")
NET_NAME=$(docker inspect -f '{{range $k, $v := .NetworkSettings.Networks}}{{$k}}{{end}}' "$CONTAINER_ID")
ZAP_CONTAINER_NAME="zap_scanner_${SCAN_ID}"

# 2. LIMPIEZA TOTAL: Borramos los archivos de 0 bytes antes de empezar
# Si el archivo existe, ZAP a veces no puede sobrescribirlo en Windows
rm -f "zap_report_${SCAN_ID}.html" "zap_report_${SCAN_ID}.json"
docker rm -f "${ZAP_CONTAINER_NAME}" 2>/dev/null || true

echo "Iniciando escaneo ZAP en red: $NET_NAME"

# 3. EJECUCIÓN: Escribimos en /zap/wrk/ pero con nombres que NO existan fuera
# Usamos --user root para saltar cualquier bloqueo de carpeta en Windows
docker run --rm \
  --user root \
  --network "$NET_NAME" \
  -v "$(pwd):/zap/wrk:rw" \
  ghcr.io/zaproxy/zaproxy:stable \
  zap-api-scan.py \
  -t "$TARGET_URL" \
  -f openapi \
  -r "zap_report_${SCAN_ID}.html" \
  -J "zap_report_${SCAN_ID}.json" \
  -I

# 4. VALIDACIÓN: Si el archivo sigue pesando 0, le damos un martillazo de permisos
if [ -f "zap_report_${SCAN_ID}.html" ]; then
    chmod 666 "zap_report_${SCAN_ID}.html"
    echo "Reporte generado con éxito."
else
    echo "Fallo crítico: El reporte no se creó."
    exit 1
fi