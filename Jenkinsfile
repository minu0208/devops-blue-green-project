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
                echo 'Building Blue-Green application'
            }
        }

        stage('Test') {
            steps {
                echo 'Testing application'
            }
        }

        stage('Deploy') {
            steps {
                echo 'Deployment stage'
            }
        }
    }
}
