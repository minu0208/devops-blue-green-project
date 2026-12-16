
pipeline {
    agent any

    stages {

        stage('Checkout') {
            steps {
                echo 'Checking out SecureFlow project'
            }
        }

        stage('Build') {
            steps {
                echo 'Building Blue application'
                sh 'docker build -t bluegreen-app:blue ./app'

                echo 'Building Green application'
                sh 'docker build -t bluegreen-app:green ./app-green'
            }
        }

        stage('Test') {
            steps {
                echo 'Testing Blue application'
                sh '''
                    docker rm -f blue-test 2>/dev/null || true
                    docker run -d --name blue-test -p 5002:5000 bluegreen-app:blue
                    sleep 5
                    curl -f http://localhost:5002/health
                    docker rm -f blue-test
                '''

                echo 'Testing Green application'
                sh '''
                    docker rm -f green-test 2>/dev/null || true
                    docker run -d --name green-test -p 5003:5000 bluegreen-app:green
                    sleep 5
                    curl -f http://localhost:5003/health
                    docker rm -f green-test
                '''
            }
        }

        stage('Bandit SAST Scan') {
            steps {
                sh '''
                    mkdir -p reports

                    echo "Running Bandit SAST scan..."

                    bandit -r app/app.py app-green/app.py \
                        -f json \
                        -o reports/bandit-report.json \
                        -lll -iii

                    echo "Bandit scan completed."
                '''
            }
        }

        stage('OWASP Dependency-Check') {
            steps {
                sh '''
                    mkdir -p reports

                    echo "Running OWASP Dependency-Check..."

                    docker run --rm \
                        -v "$(pwd):/src" \
                        -v "$(pwd)/reports:/report" \
                        -v dependency-check-data:/usr/share/dependency-check/data \
                        owasp/dependency-check:latest \
                        --enableExperimental \
                        --scan /src/requirements.txt \
                        --scan /src/app/requirements.txt \
                        --format JSON \
                        --out /report \
                        --project SecureFlow \
                        --failOnCVSS 7

                    echo "Dependency-Check completed."
                '''
            }
        }

        stage('Trivy Security Scan') {
            steps {
                sh '''
                    mkdir -p reports

                    echo "Scanning Blue image..."

                    trivy image \
                        --skip-files "**/pip/_vendor/bom.cdx.json" \
                        --exit-code 0 \
                        --severity HIGH,CRITICAL \
                        --format table \
                        --output reports/trivy-blue.txt \
                        bluegreen-app:blue

                    cat reports/trivy-blue.txt

                    echo "Scanning Green image..."

                    trivy image \
                        --skip-files "**/pip/_vendor/bom.cdx.json" \
                        --exit-code 0 \
                        --severity HIGH,CRITICAL \
                        --format table \
                        --output reports/trivy-green.txt \
                        bluegreen-app:green

                    cat reports/trivy-green.txt

                    echo "Checking CRITICAL vulnerabilities..."

                    trivy image \
                        --skip-files "**/pip/_vendor/bom.cdx.json" \
                        --exit-code 1 \
                        --severity CRITICAL \
                        bluegreen-app:blue

                    trivy image \
                        --skip-files "**/pip/_vendor/bom.cdx.json" \
                        --exit-code 1 \
                        --severity CRITICAL \
                        bluegreen-app:green

                    echo "Trivy security gate passed."
                '''
            }
        }

        stage('Deploy') {
            steps {
                echo 'Starting Blue-Green deployment'
                sh 'bash scripts/deploy.sh'
            }
        }
    }

    post {
        always {
            archiveArtifacts artifacts: 'reports/**',
                allowEmptyArchive: true

            echo 'Security reports archived.'
        }

        success {
            echo 'SecureFlow pipeline completed successfully.'
        }

        failure {
            echo 'Pipeline failed. Check the stage logs and security reports.'
        }
    }
}
