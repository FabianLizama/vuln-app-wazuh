#!/bin/bash
TARGET_URL=$1
SCAN_ID=$2

# Buscamos el ID del contenedor que contenga "-api-" en su nombre
CONTAINER_ID=$(docker ps -aqf "name=-api-")

if [ -z "$CONTAINER_ID" ]; then
    echo "ERROR: No se encontró el contenedor de la API. ¿Está corriendo?"
    exit 1
fi

# Obtenemos la red de ese contenedor específico
NET_NAME=$(docker inspect -f '{{range $k, $v := .NetworkSettings.Networks}}{{$k}}{{end}}' "$CONTAINER_ID")

echo "Contenedor detectado ID: $CONTAINER_ID"
echo "Usando red detectada: $NET_NAME"

# Asegurar archivos de reporte
touch "zap_report_${SCAN_ID}.html" "zap_report_${SCAN_ID}.json"
chmod 777 "zap_report_${SCAN_ID}.html" "zap_report_${SCAN_ID}.json"

# Esperar a que la API responda (usamos el nombre del servicio interno que Docker DNS sí reconoce)
echo "Esperando a que la API en $TARGET_URL esté lista..."
docker run --rm --network "$NET_NAME" ghcr.io/zaproxy/zaproxy:stable \
  sh -c "until curl -sSf $TARGET_URL > /dev/null; do echo '.'; sleep 2; done"

# Ejecutar el escaneo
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