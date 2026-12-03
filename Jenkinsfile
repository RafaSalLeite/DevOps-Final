pipeline {
  agent any
  options { timestamps(); skipDefaultCheckout(true) }
  environment {
    TF_IN_AUTOMATION = 'true'
    CLOUDFLARE_ACCOUNT_ID = credentials('cloudflare-account-id')
    CLOUDFLARE_API_TOKEN = credentials('cloudflare-api-token')
  }
  stages {
    stage('Checkout') { steps { checkout scm } }
    stage('Validar HTML') {
      steps {
        sh 'docker run --rm -v "$PWD:/site" --user $$(id -u):$$(id -g) node:22-alpine sh -c "npx --yes html-validate /site/*.html"'
      }
    }
    stage('SonarQube') {
      steps {
        withSonarQubeEnv('SonarQube') { sh 'sonar-scanner' }
      }
    }
    stage('Quality Gate') {
      steps {
        timeout(time: 5, unit: 'MINUTES') { waitForQualityGate abortPipeline: true }
      }
    }
    stage('Terraform Validate and Plan') {
      steps {
        dir('terraform') {
          sh 'terraform init -input=false'
          sh 'terraform validate'
          sh 'terraform plan -input=false -out=tfplan'
        }
      }
    }
    stage('Aprovação de infraestrutura') {
      steps { input message: 'O plano Terraform foi revisado. Aplicar infraestrutura?', ok: 'Aplicar' }
    }
    stage('Terraform Apply') {
      steps { dir('terraform') { sh 'terraform apply -input=false tfplan' } }
    }
    stage('Publicar no Cloudflare') {
      steps {
        sh 'npx wrangler pages deploy . --project-name "$CF_PAGES_PROJECT"'
      }
    }
  }
  post {
    always { archiveArtifacts artifacts: 'terraform/*.tfplan', allowEmptyArchive: true }
    success { echo 'Pipeline concluída: validações, infraestrutura e publicação realizadas.' }
    failure { echo 'Pipeline interrompida. A publicação não deve ocorrer após uma validação com erro.' }
  }
}

