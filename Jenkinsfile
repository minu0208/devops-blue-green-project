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
                echo 'Testing stage will be configured next'
            }
        }

        stage('Deploy') {
            steps {
                echo 'Deployment stage will be configured next'
            }
        }
    }
}

