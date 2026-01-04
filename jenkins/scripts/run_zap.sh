#!/bin/bash
TARGET_URL=$1
SCAN_ID=$2

# 1. Identificar contenedor y red
CONTAINER_ID=$(docker ps -aqf "name=-api-")
NET_NAME=$(docker inspect -f '{{range $k, $v := .NetworkSettings.Networks}}{{$k}}{{end}}' "$CONTAINER_ID")

# 2. LIMPIEZA AGRESIVA (La clave)
# Borramos los archivos de 0 bytes. Si no existen, no importa.
rm -f "zap_report_${SCAN_ID}.html" "zap_report_${SCAN_ID}.json"

echo "Iniciando escaneo ZAP en red: $NET_NAME..."

# 3. EJECUCIÓN CON PERMISOS DE ROOT
# Usamos -v para mapear la carpeta actual a /zap/wrk
# ZAP creará los archivos 'desde cero' con el usuario root del contenedor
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

# 4. LIBERAR ARCHIVOS PARA WINDOWS
# Forzamos que los archivos creados por Docker sean legibles para Jenkins/Windows
chmod 666 zap_report_${SCAN_ID}.* 2>/dev/null || true

echo "Reporte generado: zap_report_${SCAN_ID}.html"