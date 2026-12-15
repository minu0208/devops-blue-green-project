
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
                    docker run -d --name blue-test -p 5002:5000 bluegreen-app:blue
                    sleep 5
                    curl -f http://localhost:5002/health
                    docker rm -f blue-test
                '''

                echo 'Testing Green application'
                sh '''
                    docker run -d --name green-test -p 5003:5000 bluegreen-app:green
                    sleep 5
                    curl -f http://localhost:5003/health
                    docker rm -f green-test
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

