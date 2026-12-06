---
title: "Fluxo de Deploy Condicional"
description: "Tree-like diagram do flow de código até publicação"
---

# Fluxo Condicional de Deploy

## Diagrama de Decisão

```mermaid
flowchart TD
    A[Início da Pipeline] --> B[Commit em Branch]

    B --> C[Checkout SCM]
    C --> D{Validar HTML?}
    D -- Não --> E[❌ Falha - Pipeline Abortado]
    D -- Sim --> F[✅ Success]

    F --> G[Executar SonarQube]
    G --> H{Quality Gate?}
    H -- Não --> I[❌ Falha - Pipeline Abortado]
    H -- Sim --> J[✅ Success]

    J --> K[Diretório terraform]
    K --> L{Terraform Plan OK?}
    L -- Não --> M[❌ Falha - Pipeline Abortado]
    L -- Sim --> N[✅ Success]

    N --> O[▶ Aprovação Manual de Infraestrutura]
    O --> P{Approvado?}
    P -- Não --> Q[❌ Pipeline Pausado]
    P -- Sim --> R[✅ Pipeline Continua]

    R --> S[terraform apply]
    S --> T{Apply Sucesso?}
    T -- Não --> U[❌ Falha - Pipeline Abortado]
    T -- Sim --> V[✅ Success]

    V --> W[wrangler pages deploy]
    W --> X[SUCCESS]
```

## Lógica de Aprovação

```groovy
stage('Aprovação de infraestrutura') {
  steps { input message: 'O plano Terraform foi revisado. Aplicar infraestrutura?', ok: 'Aplicar' }
}
```

### Fluxo após aprovação:

1. **terraform apply**
2. **Obter nome do projeto** (output do Terraform)
3. **wrangler pages deploy** (se aprovação ocorreu)

---

```mermaid
sequenceDiagram
    participant Jenkins as Jenkins
    participant Git as Git Repository
    participant HTML as html-validate
    participant Sonar as SonarQube
    participant Terraform as Terraform
    participant Wrangler as Wrangler

    Jenkins->>Git: Checkout
    Jenkins->>HTML: Validar HTML
    HTML-->>Jenkins: ❌ Falha?

    Jenkins->>Sonar: Scanner SonarQube
    Sonar-->>Jenkins: Quality Gate?

    Jenkins->>Terraform: terraform plan
    Terraform-->>Jenkins: Plan OK?

    Jenkins->>Jenkins: Input Manual de Aprovação

    Jenkins->>Terraform: terraform apply
    Terraform-->>Jenkins: Sucesso?

    Jenkins->>Wrangler: wrangler pages deploy
    Wrangler-->>Jenkins: Published
```

## Comportamento do Terraform no Flow

```
┌─────────────────────────────────────────────────────────┐
│  Terraform gera o plano após validações PASSAR           │
│  - consulta state em R2 (se existente)                   │
│  - compara com configuração declarada                   │
│  - exibe mudanças apenas em recursos de infraestrutura  │
│                                                         │
│  Aplique PASSAR ou FRACASSAR pode interromper o deploy  │
└─────────────────────────────────────────────────────────┘
```