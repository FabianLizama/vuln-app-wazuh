#!/bin/bash
set -e

TARGET_URL=$1
SCAN_ID=$2

echo "Ejecutando ZAP usando filesystem de Jenkins"

CONTAINER_ID=$(docker ps -aqf "name=-api-")
NET_NAME=$(docker inspect -f '{{range $k, $v := .NetworkSettings.Networks}}{{$k}}{{end}}' "$CONTAINER_ID")

# ID del contenedor Jenkins
JENKINS_CONTAINER=$(docker ps -qf "name=jenkins")

# Limpieza previa
rm -f zap_report_${SCAN_ID}.html zap_report_${SCAN_ID}.json || true

docker run --rm \
  --network "$NET_NAME" \
  --volumes-from "$JENKINS_CONTAINER" \
  -w /var/jenkins_home/workspace/vuln-app-wazuh \
  ghcr.io/zaproxy/zaproxy:stable \
  zap-api-scan.py \
    -t "$TARGET_URL" \
    -f openapi \
    -r zap_report_${SCAN_ID}.html \
    -J zap_report_${SCAN_ID}.json \
    -I

chmod 666 zap_report_${SCAN_ID}.* || true

echo "✔ Reportes generados:"
ls -lh zap_report_${SCAN_ID}.*
