pipeline {
  agent any
  environment {
    AWS_DEFAULT_REGION = "ap-south-1"
  }
  stages {
    stage('Checkout') {
      steps {
        checkout scm
      }
    }
stage('Terraform Init') {
      steps {
        withCredentials([
          string(credentialsId: 'aws-access-key-id', variable: 'AWS_ACCESS_KEY_ID'),
          string(credentialsId: 'aws-secret-access-key', variable: 'AWS_SECRET_ACCESS_KEY')
        ]) {
          sh '''
            cd terraform
            terraform init -input=false
          '''
        }
      }
    }
stage('Terraform Plan') {
      steps {
        withCredentials([
          string(credentialsId: 'aws-access-key-id', variable: 'AWS_ACCESS_KEY_ID'),
          string(credentialsId: 'aws-secret-access-key', variable: 'AWS_SECRET_ACCESS_KEY')
        ]) {
          sh '''
            cd terraform
            terraform plan -out=tfplan -input=false
          '''
        }
      }
    }
stage('Terraform Apply') {
      steps {
        withCredentials([
          string(credentialsId: 'aws-access-key-id', variable: 'AWS_ACCESS_KEY_ID'),
          string(credentialsId: 'aws-secret-access-key', variable: 'AWS_SECRET_ACCESS_KEY')
        ]) {
          sh '''
            cd terraform
            terraform apply -auto-approve tfplan
          '''
        }
      }
    }
stage('Show Outputs') {
      steps {
        sh '''
          cd terraform
          terraform output
        '''
      }
    }
  }
}

