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
                sh 'docker build -t bluegreen-app:blue ./app'
                sh 'docker build -t bluegreen-app:green ./app-green'
            }
        }

        stage('Test') {
            steps {
                sh '''
                    docker run -d --name blue-test -p 5002:5000 bluegreen-app:blue
                    sleep 5
                    curl -f http://localhost:5002/health
                    docker rm -f blue-test
                '''

                sh '''
                    docker run -d --name green-test -p 5003:5000 bluegreen-app:green
                    sleep 5
                    curl -f http://localhost:5003/health
                    docker rm -f green-test
                '''
            }
        }

        stage('Trivy Security Scan') {
            steps {
                sh '''
                    trivy image --exit-code 0 --severity HIGH,CRITICAL bluegreen-app:blue
                    trivy image --exit-code 0 --severity HIGH,CRITICAL bluegreen-app:green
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
}
