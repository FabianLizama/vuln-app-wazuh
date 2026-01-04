pipeline {
    agent any
    environment {
        APP_IMAGE = "vuln-api:${env.BUILD_NUMBER}"
        APP_PORT  = "8000"
        TARGET_URL = "https://165.227.59.98:9200"  // ajusta según tu entorno
        OWASP_URL = "http://api:8000/openapi.json"
    }
    stages {
        stage('Deploy app') {
            steps {
                sh 'docker compose up -d --build api'
            }
        }

        stage('OWASP ZAP baseline') {
            steps {
                script {
                    sh 'mkdir -p reports && chmod 777 reports'
                    sh 'chmod +x jenkins/scripts/run_zap.sh'
                    sh "./jenkins/scripts/run_zap.sh ${OWASP_URL} ${env.BUILD_NUMBER}"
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
                sh "ls -la reports/" 

                publishHTML(target: [
                    allowMissing: true, 
                    alwaysLinkToLastBuild: true,
                    keepAll: true,
                    reportDir: 'reports',
                    reportFiles: "zap_report_${scanId}.html",
                    reportName: "OWASP ZAP Report"
                ])

                archiveArtifacts artifacts: "reports/*.html, reports/*.json", allowEmptyArchive: true
            }
        }
    }
}