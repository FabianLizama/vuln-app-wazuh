pipeline {
    agent any
    environment {
        APP_IMAGE = "vuln-api:${env.BUILD_NUMBER}"
        APP_PORT  = "8000"
        TARGET_URL = "https://165.227.59.98:9200"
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
    }

    post {
        always {
            archiveArtifacts artifacts: 'reports/*.html, reports/*.json', fingerprint: true
            
            publishHTML(target: [
                allowMissing: false,
                alwaysLinkToLastBuild: true,
                keepAll: true,
                reportDir: 'reports',
                reportFiles: 'zap_report.html',
                reportName: 'OWASP ZAP Report'
            ])
        }
    } 
} 