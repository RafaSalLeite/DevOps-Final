pipeline {
    agent { label 'p4-linux' }
    options {
        skipDefaultCheckout(true)
        disableConcurrentBuilds()
        timeout(time: 30, unit: 'MINUTES')
    }
    environment {
        TF_VAR_nome_projeto = 'aurora-social-p4-troque'
        TF_IN_AUTOMATION = 'true'
        STATE_FILE = '/home/jenkins/tfstate/aurora-social.tfstate'
    }
    stages {
        stage('SCM') {
            steps { checkout scm }
        }
        stage('HTMLHint') {
            steps {
                sh 'npm ci'
                sh 'npm test'
            }
        }
        stage('SonarQube') {
            steps {
                script {
                    def scanner = tool 'sonar-scanner'
                    withSonarQubeEnv('SonarServer') {
                        sh "${scanner}/bin/sonar-scanner -Dsonar.qualitygate.wait=true -Dsonar.qualitygate.timeout=300"
                    }
                }
            }
        }
        stage('Terraform validate e plan') {
            steps {
                withCredentials([string(credentialsId: 'cloudflare-token', variable: 'CLOUDFLARE_API_TOKEN'),
                                 string(credentialsId: 'cloudflare-account-id', variable: 'TF_VAR_account_id')]) {
                    dir('infra') {
                        sh '''
                            terraform fmt -check
                            terraform init -input=false
                            terraform validate
                            terraform plan -input=false -state="$STATE_FILE" -out=p4.tfplan
                        '''
                    }
                }
            }
        }
        stage('Aprovar infraestrutura') {
            steps {
                input message: 'Revise o plano. Autoriza aplicar a infraestrutura?', ok: 'Aprovar'
            }
        }
        stage('Terraform apply') {
            steps {
                withCredentials([string(credentialsId: 'cloudflare-token', variable: 'CLOUDFLARE_API_TOKEN'),
                                 string(credentialsId: 'cloudflare-account-id', variable: 'TF_VAR_account_id')]) {
                    dir('infra') {
                        sh 'terraform apply -input=false -state="$STATE_FILE" p4.tfplan'
                        sh 'terraform output -state="$STATE_FILE" -raw url'
                    }
                }
            }
        }
        stage('Publicar Cloudflare') {
            steps {
                withCredentials([string(credentialsId: 'cloudflare-token', variable: 'CLOUDFLARE_API_TOKEN'),
                                 string(credentialsId: 'cloudflare-account-id', variable: 'CLOUDFLARE_ACCOUNT_ID')]) {
                    sh 'npx --no-install wrangler pages deploy site --project-name="$TF_VAR_nome_projeto" --branch=main'
                }
            }
        }
    }
    post {
        always { sh 'rm -f infra/p4.tfplan' }
        success { echo 'Publicado. Teste as páginas e links.' }
        failure { echo 'Falha: confira a etapa e o console.' }
    }
}
