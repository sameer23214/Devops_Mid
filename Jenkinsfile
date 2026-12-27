pipeline {
  agent any
  environment {
    TAG = "${env.BUILD_NUMBER}"
    PATH = "C:\\Users\\samee\\AppData\\Local\\Programs\\DockerDesktop\\resources\\bin;${env.PATH}"
  }
  stages {
    stage('Docker Check') {
      steps {
        bat 'docker version'
        bat 'docker compose version'
      }
    }
    stage('Build') {
      steps { bat 'docker build -t portal:%TAG% .' }
    }
    stage('Test with Docker') {
      steps {
        bat 'if exist reports rmdir /s /q reports'
        bat 'mkdir reports'
        script {
          def code = bat(returnStatus: true, script: 'docker run --name test-docker-%TAG% portal:%TAG% python -m pytest --junitxml=/tmp/r.xml')
          bat 'docker cp test-docker-%TAG%:/tmp/r.xml reports/docker.xml'
          if (code != 0) { error 'Docker tests failed' }
        }
      }
    }
    stage('Test with Compose') {
      steps {
        script {
          def code = bat(returnStatus: true, script: 'docker compose run --name test-compose-%TAG% test python -m pytest --junitxml=/tmp/r.xml')
          bat 'docker cp test-compose-%TAG%:/tmp/r.xml reports/compose.xml'
          if (code != 0) { error 'Compose tests failed' }
        }
      }
    }
    stage('Deploy') {
      steps { bat 'docker compose up -d --no-build portal' }
    }
    stage('Health Check') {
      steps {
        bat 'docker compose up -d --no-build --wait --wait-timeout 60 portal'
        bat '''docker compose exec -T portal python -c "import urllib.request; print(urllib.request.urlopen('http://localhost:5000').status)"'''
      }
    }
    stage('Push Image') {
      steps {
        withCredentials([usernamePassword(credentialsId: 'dockerhub', usernameVariable: 'DH_USER', passwordVariable: 'DH_PASS')]) {
          bat '@echo %DH_PASS%| docker login -u %DH_USER% --password-stdin'
          bat 'docker tag portal:%TAG% %DH_USER%/submission-portal:%GIT_COMMIT%'
          bat 'docker push %DH_USER%/submission-portal:%GIT_COMMIT%'
          bat 'docker logout'
        }
      }
    }
  }
  post {
    always {
      bat(returnStatus: true, script: 'docker rm -f test-docker-%TAG% test-compose-%TAG%')
      junit allowEmptyResults: true, testResults: 'reports/*.xml'
    }
  }
}