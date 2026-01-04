pipeline {
    agent any
    environment {
        APP_IMAGE = "vuln-api:${env.BUILD_NUMBER}"
        APP_PORT  = "8000"
        TARGET_URL = "https://165.227.59.98:9200"  // ajusta según tu entorno
    }
    stages {
        stage('Deploy app') {
            steps {
                sh 'docker compose up -d --build api'
            }
        }

        stage('Debug OWASP ZAP') {
            steps {
                script {
                    sh 'chmod +x jenkins/scripts/run_zap.sh'

                    // 1️⃣ Mostrar versión de ZAP
                    sh 'docker run --rm ghcr.io/zaproxy/zaproxy:stable zap.sh -version'

                    // 2️⃣ Ejecutar el scan en modo debug y verbose
                    sh """
                    docker run --rm --network host -v $(pwd):/zap/wrk:rw ghcr.io/zaproxy/zaproxy:stable \
                    zap-baseline.py \
                    -t http://api:8000/openapi.json \
                    -r zap_report_${env.BUILD_NUMBER}.html \
                    -J zap_report_${env.BUILD_NUMBER}.json \
                    -d
                    """

                    // 3️⃣ Listar directorio de reportes para ver qué se creó
                    sh 'ls -l reports'
                    sh 'ls -l $(pwd)/reports'

                    // 4️⃣ Opcional: mostrar logs de ZAP (si existen)
                    sh 'cat $(pwd)/reports/zap_report_${env.BUILD_NUMBER}.log || echo "No hay logs generados"'
                }
            }
        }

        stage('OWASP ZAP baseline') {
            steps {
                script {
                    sh "chmod +x jenkins/scripts/run_zap.sh"
                    sh "jenkins/scripts/run_zap.sh http://api:8000/openapi.json ${env.BUILD_NUMBER}"
                }
            }
        }
        stage('Sincronizar vulnerabilidades desde Wazuh') {
            steps {
                script {
                    sh """
                    TOKEN=\$(curl -s -X POST ${TARGET_URL}/auth/login \
                        -H "Content-Type: application/x-www-form-urlencoded" \
                        -d "username=admin&password=admin" | python3 -c "import sys, json; print(json.load(sys.stdin)['access_token'])")

                    curl -s -X POST ${TARGET_URL}/vulns/sync \
                        -H "Authorization: Bearer \$TOKEN" \
                        -H "Content-Type: application/json"
                    """
                }
            }
        }
    } 

    post {
        always {
            script {
                def scanId = env.BUILD_NUMBER
                publishHTML(target: [
                allowMissing: false,
                alwaysLinkToLastBuild: true,
                keepAll: true,
                reportDir: 'reports',
                reportFiles: "zap_report_${scanId}.html",
                reportName: "OWASP ZAP Report"
            ])

            archiveArtifacts artifacts: "reports/zap_report_${scanId}.html,reports/zap_report_${scanId}.json", onlyIfSuccessful: false

            }
        }
    }
}