pipeline {
    agent any

    options {
        timestamps()
        timeout(time: 30, unit: 'MINUTES')
        buildDiscarder(logRotator(numToKeepStr: '10'))
        disableConcurrentBuilds()
    }

    environment {
        IMAGE_NAME     = 'ci-taskboard-api'
        DOCKERHUB_REPO = 'santiagohp/ci-taskboard-api'   // ajustar a tu usuario de Docker Hub
        API_PORT       = '18080'                          // 8080 lo ocupa Jenkins
        CI_RUN_ID      = "jenkins-${env.BUILD_NUMBER}"
        DOTNET_CLI_TELEMETRY_OPTOUT = '1'
        DOTNET_NOLOGO  = '1'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
                sh 'git log -1 --pretty="%h %an: %s"'
            }
        }

        stage('Herramientas') {
            steps {
                sh '''
                    dotnet --version
                    docker version --format "Docker {{.Server.Version}}"
                    docker compose version
                '''
            }
        }

        stage('Restore & Build') {
            steps {
                sh 'dotnet restore TaskBoard.sln'
                sh 'dotnet build TaskBoard.sln --no-restore -c Release'
            }
        }

        stage('Unit Tests') {
            steps {
                sh '''dotnet test TaskBoard.sln --no-build -c Release \
                      --logger "console;verbosity=normal" \
                      --logger "junit;LogFilePath=TestResults/{assembly}.xml"'''
            }
            post {
                always { junit allowEmptyResults: true, testResults: '**/TestResults/*.xml' }
            }
        }

        stage('Docker Build') {
            steps {
                // El Dockerfile vive en src/TaskBoard.Api, no en la raíz
                sh '''docker build \
                      -t $IMAGE_NAME:$BUILD_NUMBER -t $IMAGE_NAME:latest \
                      -f src/TaskBoard.Api/Dockerfile src/TaskBoard.Api'''
                sh 'docker image ls $IMAGE_NAME'
            }
        }

        stage('Integration Test') {
            steps {
                sh 'bash scripts/ci-integration-test.sh'
            }
            post {
                always { archiveArtifacts artifacts: 'compose-logs.txt', allowEmptyArchive: true }
            }
        }

        stage('Push Docker Hub') {
            when { branch 'main' }
            steps {
                withCredentials([usernamePassword(credentialsId: 'dockerhub-credentials',
                                                  usernameVariable: 'DH_USER',
                                                  passwordVariable: 'DH_PASS')]) {
                    sh '''
                        echo "$DH_PASS" | docker login -u "$DH_USER" --password-stdin
                        docker tag $IMAGE_NAME:$BUILD_NUMBER $DOCKERHUB_REPO:$BUILD_NUMBER
                        docker tag $IMAGE_NAME:$BUILD_NUMBER $DOCKERHUB_REPO:latest
                        docker push $DOCKERHUB_REPO:$BUILD_NUMBER
                        docker push $DOCKERHUB_REPO:latest
                    '''
                }
            }
        }
    }

    post {
        always {
            sh 'docker compose -f docker-compose.yml -f docker-compose.ci.yml down -v --remove-orphans || true'
            sh 'docker logout || true'
            cleanWs()
        }
        success { echo "Build ${env.BUILD_NUMBER} exitoso" }
        failure { echo "Build ${env.BUILD_NUMBER} fallido: revisar la etapa marcada en rojo" }
    }
}
