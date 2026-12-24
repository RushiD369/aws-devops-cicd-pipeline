
pipeline {
    agent any

        triggers {
        pollSCM('H/2 * * * *')
    }
	
    options {
        timestamps()
        disableConcurrentBuilds()
    }

    stages {

        stage('1. Checkout') {
            steps {
                echo 'Checking out source code from GitHub'
                checkout scm
            }
        }

        stage('2. Validate Project') {
            steps {
                bat '''
                if not exist app\\main.py (
                    echo Application entry point missing
                    exit /b 1
                )

                if not exist Dockerfile (
                    echo Dockerfile missing
                    exit /b 1
                )

                echo Project structure verified successfully
                '''
            }
        }

        stage('3. Git Information') {
            steps {
                bat 'git log -1 --oneline'
                bat 'git status --short'
            }
        }

        stage('4. Pipeline Verification') {
            steps {
                echo 'GitHub source integration successful'
                echo 'Ready for Docker build and testing'
            }
        }
    }

    post {
        success {
            echo 'GitHub CI pipeline completed successfully'
        }

        failure {
            echo 'Pipeline failed. Check console output'
        }

        always {
            echo 'Pipeline execution finished'
        }
    }
}
