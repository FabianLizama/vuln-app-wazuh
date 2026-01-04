#!/bin/bash
TARGET=$1
BUILD_ID=$2
NETWORK="vuln-app-wazuh_app-network"

echo "Ejecutando OWASP ZAP contra: $TARGET"

# Nota el cambio: usamos 'zap-api-scan.py' o 'zap-baseline.py' 
# que son los entrypoints estándar, o llamamos a la ruta completa.

docker run --rm \
    --user root \
    --network=$NETWORK \
    -v "$(pwd)/reports:/zap/wrk:rw" \
    ghcr.io/zaproxy/zaproxy:stable \
    zap-api-scan.py -t "$TARGET" -f openapi \
    -r "zap_report.html" \
    -J "zap_report.json" || echo "ZAP finalizó con hallazgos (esto es normal)"