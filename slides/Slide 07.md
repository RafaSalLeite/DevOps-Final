---
title: "Estágios de Verificação do Pipeline"
description: "Validações de qualidade HTML, SonarQube e Terraform"
---

# Verificações do Pipeline

## 1. HTML Validation

### Ferramenta: `html-validate`

```bash
docker run --rm \
  -v "$PWD:/site" \
  --user $(id -u):$(id -g) \
  node:22-alpine sh -c \
  "npx --yes html-validate /site/*.html"
```

**Validações realizadas**:
- Estrutura HTML5 correta
- Atributos obrigatórios presentes
- Links e imagens válidos
- Acessibilidade básica

---

## 2. SonarQube Quality Gate

### Configuração: `sonar-project.properties`

```properties
sonar.projectKey=aurora-social
sonar.projectName=Aurora Social
sonar.sources=.
sonar.exclusions=docs/**,terraform/**,**/*.md
sonar.sourceEncoding=UTF-8
```

**Ferramentas integradas**:
- Cálculo de cobertura de código
- Código duplicado
- Bugs e vulnerabilidades
- Non-compliance de código
- Complexidade ciclomática

### Quality Gate

```groovy
timeout(time: 5, unit: 'MINUTES') {
  waitForQualityGate abortPipeline: true
}
```

**Status permitidos**:
- ✅ Conforme (Green)
- ⚠️ Warning tolerável (Yellow)
- ❌ Bloqueante (Red = abort)

---

## 3. Terraform Plan

### Etapas antes do `apply`

```groovy
stage('Terraform Validate and Plan') {
  steps {
    dir('terraform') {
      sh '''
        terraform init -input=false \
          -backend-config="bucket=$TF_STATE_BUCKET" \
          -backend-config="key=aurora-social/terraform.tfstate" \
          -backend-config="region=auto" \
          -backend-config="endpoint=https://$CLOUDFLARE_ACCOUNT_ID.r2.cloudflarestorage.com" \
          -backend-config="access_key=$R2_ACCESS_KEY_ID" \
          -backend-config="secret_key=$R2_SECRET_ACCESS_KEY" \
          -backend-config="skip_credentials_validation=true" \
          -backend-config="skip_region_validation=true" \
          -backend-config="skip_requesting_account_id=true" \
          -backend-config="skip_s3_checksum=true"
        terraform validate
        terraform plan -input=false -out=tfplan \
          -var="cloudflare_api_token=$CLOUDFLARE_API_TOKEN" \
          -var="account_id=$CLOUDFLARE_ACCOUNT_ID" \
          -var="project_name=$CF_PAGES_PROJECT"
      '''
    }
  }
}
```

**Saída do `terraform plan`**:
- Recursos a serem criados/modificados/destruídos
- Changes plan only - não aplica automaticamente
- Inclui apenas alterações em recursos de infraestrutura
- Não mostra mudanças apenas em arquivos HTML

---
**Nota**: `terraform plan` ocorre **antes** da aprovação e valida apenas mudanças em infraestrutura.