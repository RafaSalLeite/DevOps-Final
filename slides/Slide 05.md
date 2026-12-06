---
title: "Estrutura do Pipeline CI/CD"
description: "Visão geral do pipeline Jenkins"
---

# Pipeline CI/CD - Estrutura Completa

## Objetivos do Pipeline

1. **Validar código** HTML antes do deploy
2. **Analisar qualidade** via SonarQube
3. **Gerate um plano Terraform** para aprovação
4. **Aplicar infraestrutura** (Cloudflare Pages)
5. **Publicar em produção** via Wrangler

## Stages do Pipeline

```mermaid
gantt
    title Pipeline CI/CD
    dateFormat  HH:mm
    axisFormat  %H:%M

    section Validações
    Checkout SCM                    :a1, 08:00, 2m
    Validar HTML                    :crit, after a1, 3m
    SonarQube                       :after a1, 4m
    Quality Gate                    :after a1, 5m

    section Infraestrutura
    Terraform Initialize            :after a1, 3m
    Terraform Validate              :after a1, 2m
    Terraform Plan                  :after a1, 3m
    Aprovação de Infraestrutura     :crit, after a1, 0m
    Terraform Apply                 :after a1, 5m

    section Deploy
    Deploy Wrangler                 :after a1, 2m
```

## Variáveis de Ambiente

```groovy
environment {
  TF_IN_AUTOMATION = 'true'
  CLOUDFLARE_ACCOUNT_ID = credentials('cloudflare-account-id')
  CLOUDFLARE_API_TOKEN = credentials('cloudflare-api-token')
  R2_ACCESS_KEY_ID = credentials('r2-access-key-id')
  R2_SECRET_ACCESS_KEY = credentials('r2-secret-access-key')
  TF_STATE_BUCKET = 'aurora-social-tfstate'
  CF_PAGES_PROJECT = 'aurora-social-site'
}
```

---
**Notas**:
- Aprovação manual na etapa "Aprovação de Infraestrutura"
- Qualquer erro interrompe o pipeline antes de publicar
- Terraform cria o projeto Cloudflare Pages (primeira execução)