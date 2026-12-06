pipeline {
  agent any
  options { timestamps(); skipDefaultCheckout(true) }
  environment {
    TF_IN_AUTOMATION = 'true'
    CLOUDFLARE_ACCOUNT_ID = credentials('cloudflare-account-id')
    CLOUDFLARE_API_TOKEN = credentials('cloudflare-api-token')
    R2_ACCESS_KEY_ID = credentials('r2-access-key-id')
    R2_SECRET_ACCESS_KEY = credentials('r2-secret-access-key')
    TF_STATE_BUCKET = 'PREENCHER-NOME-DO-BUCKET-R2'
    CF_PAGES_PROJECT = 'aurora-social-site'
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
          sh '''terraform init -input=false \
            -backend-config="bucket=$TF_STATE_BUCKET" \
            -backend-config="key=aurora-social/terraform.tfstate" \
            -backend-config="region=auto" \
            -backend-config="endpoint=https://$CLOUDFLARE_ACCOUNT_ID.r2.cloudflarestorage.com" \
            -backend-config="access_key=$R2_ACCESS_KEY_ID" \
            -backend-config="secret_key=$R2_SECRET_ACCESS_KEY" \
            -backend-config="skip_credentials_validation=true" \
            -backend-config="skip_region_validation=true" \
            -backend-config="skip_requesting_account_id=true" \
            -backend-config="skip_s3_checksum=true"'''
          sh 'terraform validate'
          sh 'terraform plan -input=false -out=tfplan -var="cloudflare_api_token=$CLOUDFLARE_API_TOKEN" -var="account_id=$CLOUDFLARE_ACCOUNT_ID" -var="project_name=$CF_PAGES_PROJECT"'
        }
      }
    }
    stage('Aprovação de infraestrutura') {
      steps { input message: 'O plano Terraform foi revisado. Aplicar infraestrutura?', ok: 'Aplicar' }
    }
    stage('Terraform Apply') {
      steps {
        dir('terraform') {
          sh 'terraform apply -input=false tfplan'
          script { env.CF_PAGES_PROJECT = sh(script: 'terraform output -raw pages_project_name', returnStdout: true).trim() }
        }
      }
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

