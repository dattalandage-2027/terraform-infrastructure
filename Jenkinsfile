pipeline {
  agent {
    label 'docker-ci'
  }

  options {
    timestamps()
    timeout(time: 30, unit: 'MINUTES')
    disableConcurrentBuilds()
    skipDefaultCheckout(true)
    buildDiscarder(logRotator(numToKeepStr: '20'))
  }

  environment {
    AWS_DEFAULT_REGION = 'ap-south-1'
    TF_IN_AUTOMATION = 'true'
    TF_INPUT = 'false'
  }

  stages {
    stage('Checkout') {
      steps {
        checkout scm
      }
    }

    stage('Terraform CLI') {
      steps {
        sh 'terraform version'
      }
    }

    stage('Terraform Format') {
      steps {
        sh 'terraform fmt -check -recursive'
      }
    }

    stage('Terraform Init and Validate') {
      steps {
        withCredentials([
          [$class: 'AmazonWebServicesCredentialsBinding', credentialsId: 'aws-terraform-credentials'],
          file(credentialsId: 'terraform-backend-hcl', variable: 'TF_BACKEND_CONFIG')
        ]) {
          sh '''
            terraform init -input=false -backend-config="$TF_BACKEND_CONFIG"
            terraform validate
          '''
        }
      }
    }

    stage('Plan Ubuntu EC2 instances') {
      steps {
        withCredentials([
          [$class: 'AmazonWebServicesCredentialsBinding', credentialsId: 'aws-terraform-credentials'],
          file(credentialsId: 'terraform-backend-hcl', variable: 'TF_BACKEND_CONFIG'),
          file(credentialsId: 'terraform-tfvars', variable: 'TFVARS_FILE')
        ]) {
          sh '''
            terraform init -input=false -backend-config="$TF_BACKEND_CONFIG"
            terraform plan -input=false -var-file="$TFVARS_FILE" -out=tfplan
          '''
        }
      }
    }

    stage('Apply Ubuntu EC2 on dev') {
      steps {
        input message: 'Review the Ubuntu EC2 plan, then approve AWS changes?', ok: 'Apply'

        withCredentials([
          [$class: 'AmazonWebServicesCredentialsBinding', credentialsId: 'aws-terraform-credentials'],
          file(credentialsId: 'terraform-backend-hcl', variable: 'TF_BACKEND_CONFIG'),
          file(credentialsId: 'terraform-tfvars', variable: 'TFVARS_FILE')
        ]) {
          sh '''
            terraform init -input=false -backend-config="$TF_BACKEND_CONFIG"
            terraform apply -input=false -auto-approve tfplan
            echo 'Ubuntu EC2 instance IDs, IPs, and SSH commands:'
            terraform output -no-color
          '''
        }
      }
    }
  }

  post {
    always {
      sh 'rm -f tfplan'
      deleteDir()
    }
  }
}
