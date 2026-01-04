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

# Identificar contenedor API
CONTAINER_ID=$(docker ps -qf "name=api-")
if [ -z "$CONTAINER_ID" ]; then
    echo "Error: no se encontró contenedor API corriendo"
    exit 1
fi

# Detectar red del contenedor API
NET_NAME=$(docker inspect -f '{{range $k, $v := .NetworkSettings.Networks}}{{$k}}{{end}}' "$CONTAINER_ID")
echo "Usando red: $NET_NAME"

docker run --rm --network=${3:-app-network} \
    -v "$(pwd)/reports:/zap/wrk:rw" \
    -u root \
    ghcr.io/zaproxy/zaproxy:stable zap.py -cmd \
    -t $1 \
    -format html \
    -report "zap_report_$2.html" 

# Verificar reportes
echo "Reportes generados:"
ls -lh "$REPORT_DIR/zap_report_${SCAN_ID}.*"
