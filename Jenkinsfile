
pipeline {
    agent any

    triggers {
        pollSCM('H/2 * * * *')
    }

    options {
        timestamps()
        disableConcurrentBuilds()
    }

    environment {
        AWS_REGION = 'us-east-1'
        ECR_REPOSITORY = 'safeai-app'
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
                if not exist app\\main.py exit /b 1
                if not exist Dockerfile exit /b 1
                echo Project structure verified
                '''
            }
        }

        stage('3. Git Information') {
            steps {
                bat 'git log -1 --oneline'
            }
        }

        stage('4. Docker Build') {
            steps {
                echo 'Building Docker image'
                bat '"%DOCKER_EXE%" build -t safeai-app:%BUILD_NUMBER% .'
            }
        }

        stage('5. Trivy Security Scan') {
            steps {
                echo 'Scanning Docker image for vulnerabilities'
                bat '"%TRIVY_EXE%" image --severity HIGH,CRITICAL --exit-code 0 safeai-app:%BUILD_NUMBER%'
            }
        }

        stage('6. SonarQube Code Analysis') {
            steps {
                echo 'Starting SonarQube code analysis'

                script {
                    def scannerHome = tool 'SonarScanner'

                    withSonarQubeEnv('SonarQube-Local') {
                        bat """
                        "${scannerHome}\\bin\\sonar-scanner.bat" ^
                        -Dsonar.projectKey=safeai-assignment ^
                        -Dsonar.projectName=SafeAI-Assignment ^
                        -Dsonar.sources=app ^
                        -Dsonar.sourceEncoding=UTF-8 ^
                        -Dsonar.qualitygate.wait=true ^
                        -Dsonar.qualitygate.timeout=300
                        """
                    }
                }
            }
        }

        stage('7. Run Docker Container') {
            steps {
                echo 'Starting application container'

                bat '''
                "%DOCKER_EXE%" rm -f safeai-ci-%BUILD_NUMBER% 2>NUL
                "%DOCKER_EXE%" run -d --name safeai-ci-%BUILD_NUMBER% -p 18000:8000 safeai-app:%BUILD_NUMBER%
                '''
            }
        }

        stage('8. Application Health Test') {
            steps {
                echo 'Testing application health endpoint'

                bat '''
                powershell -NoProfile -Command "Start-Sleep -Seconds 5; $r = Invoke-RestMethod -Uri 'http://localhost:18000/health' -TimeoutSec 15; if ($r.status -ne 'healthy') { throw 'Health check failed' }; Write-Host 'Application health check passed'"
                '''
            }
        }

        stage('9. Push Docker Image to AWS ECR') {
            steps {
                echo 'Authenticating with AWS ECR'

                withCredentials([
                    usernamePassword(
                        credentialsId: 'aws-ecr-credentials',
                        usernameVariable: 'AWS_ACCESS_KEY_ID',
                        passwordVariable: 'AWS_SECRET_ACCESS_KEY'
                    )
                ]) {
                    script {
                        def accountId = bat(
                            script: '@aws sts get-caller-identity --query Account --output text',
                            returnStdout: true
                        ).trim()

                        if (!(accountId ==~ /\d{12}/)) {
                            error('Unable to determine a valid AWS account ID')
                        }

                        env.ECR_REGISTRY = "${accountId}.dkr.ecr.${env.AWS_REGION}.amazonaws.com"

                        echo "Using ECR registry: ${env.ECR_REGISTRY}"

                        bat '''
                        aws ecr get-login-password --region %AWS_REGION% | "%DOCKER_EXE%" login --username AWS --password-stdin %ECR_REGISTRY%

                        if errorlevel 1 exit /b 1

                        "%DOCKER_EXE%" tag safeai-app:%BUILD_NUMBER% %ECR_REGISTRY%/%ECR_REPOSITORY%:%BUILD_NUMBER%

                        if errorlevel 1 exit /b 1

                        "%DOCKER_EXE%" push %ECR_REGISTRY%/%ECR_REPOSITORY%:%BUILD_NUMBER%

                        if errorlevel 1 exit /b 1
                        '''
                    }
                }
            }
        }

        stage('10. Deploy to AWS EC2') {
            steps {
                echo 'Deploying application to EC2'

                withCredentials([
                    sshUserPrivateKey(
                        credentialsId: 'ec2-ssh-key',
                        keyFileVariable: 'SSH_KEY',
                        usernameVariable: 'SSH_USER'
                    )
                ]) {
                    bat '''
                    echo Restricting SSH private key permissions...

                    icacls "%SSH_KEY%" /inheritance:r
                    if errorlevel 1 exit /b 1

                    icacls "%SSH_KEY%" /grant:r "*S-1-5-18:(R)"
                    if errorlevel 1 exit /b 1

                    echo Connecting to EC2...

                    "%SSH_EXE%" -o BatchMode=yes -o StrictHostKeyChecking=accept-new -i "%SSH_KEY%" %SSH_USER%@%EC2_HOST% "aws ecr get-login-password --region %AWS_REGION% | docker login --username AWS --password-stdin %ECR_REGISTRY% && docker pull %ECR_REGISTRY%/%ECR_REPOSITORY%:%BUILD_NUMBER% && (docker rm -f safeai-app || true) && docker run -d --name safeai-app --restart unless-stopped -p 80:8000 %ECR_REGISTRY%/%ECR_REPOSITORY%:%BUILD_NUMBER% && sleep 5 && curl -fsS http://localhost/health"
                    '''
                }
            }
        }
    }

    post {
        success {
            echo 'BUILD SUCCESSFUL - Application deployed to AWS EC2!'
        }

        failure {
            echo 'BUILD FAILED - Check Jenkins console output.'
        }

        always {
            bat '''
            "%DOCKER_EXE%" rm -f safeai-ci-%BUILD_NUMBER% 2>NUL
            exit /b 0
            '''
            echo 'Test container cleanup completed'
        }
    }
}
