#!/bin/bash
TARGET_URL=$1
SCAN_ID=$2

# Permisos para que ZAP escriba en la carpeta mapeada
chmod 777 $(pwd)

docker run --rm \
  --network="nombre_de_tu_proyecto_app-network" \
  -v $(pwd):/zap/wrk:rw \
  ghcr.io/zaproxy/zaproxy:stable \
  zap-baseline.py \
  -t "$TARGET_URL" \
  -r "zap_report_${SCAN_ID}.html" \
  -J "zap_report_${SCAN_ID}.json" \
  -I