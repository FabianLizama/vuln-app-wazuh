#!/bin/bash
set -e

TARGET_URL=$1
SCAN_ID=$2

echo "Ejecutando ZAP usando filesystem de Jenkins"

NET_NAME=$(docker inspect -f '{{range $k, $v := .NetworkSettings.Networks}}{{$k}}{{end}}' \
  $(docker ps -aqf "name=-api-"))

JENKINS_CONTAINER=$(docker ps -qf "name=jenkins")

docker run --rm \
  --network "$NET_NAME" \
  --volumes-from "$JENKINS_CONTAINER" \
  ghcr.io/zaproxy/zaproxy:stable \
  bash -c "
    mkdir -p /zap/wrk &&
    cd /var/jenkins_home/workspace/vuln-app-wazuh &&
    ln -sf /var/jenkins_home/workspace/vuln-app-wazuh /zap/wrk &&
    zap-api-scan.py \
      -t '$TARGET_URL' \
      -f openapi \
      -r zap_report_${SCAN_ID}.html \
      -J zap_report_${SCAN_ID}.json \
      -I
  "

chmod 666 zap_report_${SCAN_ID}.* || true

echo "✔ Reportes generados:"
ls -lh zap_report_${SCAN_ID}.*
