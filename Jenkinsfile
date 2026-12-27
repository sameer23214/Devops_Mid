pipeline {
  agent any
  environment { TAG = "${env.BUILD_NUMBER}" }
  stages {
    stage('Docker Check') {
      steps { sh 'docker version && docker compose version' }
    }
    stage('Build') {
      steps { sh 'docker build -t portal:$TAG .' }
    }
    stage('Test with Docker') {
      steps {
        sh '''
          rm -rf reports && mkdir reports
          set +e
          docker run --name test-docker-$TAG portal:$TAG python -m pytest --junitxml=/tmp/r.xml
          code=$?
          docker cp test-docker-$TAG:/tmp/r.xml reports/docker.xml
          exit $code
        '''
      }
    }
    stage('Test with Compose') {
      steps {
        sh '''
          set +e
          docker compose run --name test-compose-$TAG test python -m pytest --junitxml=/tmp/r.xml
          code=$?
          docker cp test-compose-$TAG:/tmp/r.xml reports/compose.xml
          exit $code
        '''
      }
    }
    stage('Deploy') {
      steps { sh 'docker compose up -d --no-build portal' }
    }
    stage('Health Check') {
      steps {
        sh 'docker compose up -d --no-build --wait --wait-timeout 60 portal'
        sh '''docker compose exec -T portal python -c "import urllib.request; print(urllib.request.urlopen('http://localhost:5000').status)"'''
      }
    }
    stage('Push Image') {
      steps {
        withCredentials([usernamePassword(credentialsId: 'dockerhub', usernameVariable: 'U', passwordVariable: 'P')]) {
          sh '''
            echo "$P" | docker login -u "$U" --password-stdin
            docker tag portal:$TAG $U/submission-portal:$GIT_COMMIT
            docker push $U/submission-portal:$GIT_COMMIT
            docker logout
          '''
        }
      }
    }
  }
  post {
    always {
      sh 'docker rm -f test-docker-$TAG test-compose-$TAG || true'
      junit allowEmptyResults: true, testResults: 'reports/*.xml'
    }
  }
}
