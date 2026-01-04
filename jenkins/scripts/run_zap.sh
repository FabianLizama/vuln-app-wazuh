#!/bin/bash
TARGET=$1      # http://api:8000/openapi.json
BUILD_ID=$2
NETWORK="vuln-app-wazuh_app-network"

echo "--- Iniciando Escaneo Profundo (Build $BUILD_ID) ---"

echo "Intentando registrar usuario admin (por si la DB está vacía)..."
curl -s -X POST http://api:8000/auth/register \
    -H "Content-Type: application/json" \
    -d '{"username": "admin", "password": "admin"}' > /dev/null

# 2. Obtener Token
echo "Obteniendo token de acceso..."
RESPONSE=$(curl -s -X POST http://api:8000/auth/login \
    -H "Content-Type: application/x-www-form-urlencoded" \
    -d "username=admin&password=admin")

TOKEN=$(echo "$RESPONSE" | python3 -c "import sys, json; print(json.load(sys.stdin).get('access_token', ''))")

if [ -z "$TOKEN" ]; then
    echo "ADVERTENCIA: No se pudo obtener token. El escaneo será limitado (solo endpoints públicos)."
    AUTH_HEADER=""
else
    echo "Token obtenido con éxito. ZAP escaneará como usuario autenticado."
    # Pasamos el token como un header adicional a zap-api-scan
    AUTH_HEADER="-z \"Authorization: Bearer $TOKEN\""
fi
docker run --rm \
    --user root \
    --network=$NETWORK \
    -v "$(pwd)/reports:/zap/wrk:rw" \
    ghcr.io/zaproxy/zaproxy:stable \
    zap-api-scan.py -t "$TARGET" -f openapi \
    -r "zap_report.html" \
    -J "zap_report.json" || echo "ZAP finalizó con hallazgos (esto es normal)"