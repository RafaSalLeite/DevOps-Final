---
title: "Diagrama de Rede e Infraestrutura"
description: "Arquitetura Cloudflare Pages, R2 e Jenkins"
---

# Arquitetura de Rede e Infraestrutura

## Diagrama Completo

```mermaid
flowchart LR
    subgraph GitHub [GitHub]
        G[Repository<br/>DevOps-Final]
        GP[Branch Protection<br/>+ PR Workflow]
        GI[Jenkins Pipeline]
    end

    subgraph Jenkins [Jenkins]
        J[Agent Docker<br/>+ Quality Tools]
        JV[Validations<br/>+ Terraform]
        JA[Approval Gates<br/>+ Deploy]
    end

    subgraph Cloudflare [Cloudflare]
        CP[Cloudflare Pages<br/>aurora-social-site]
        R2[R2 Storage<br/>Remote State Bucket]
    end

    subgraph Sources [Source Files]
        H[HTML Files<br/>index.html<br/>projeto.html<br/>participar.html]
        T[terraform/terraform.tf]
    end

    subgraph Local [Development]
        D[Docker Compose<br/>localhost:8080]
    end

    G <--git push--> CP
    G --> GI
    G --> G

    GI --> JV
    JV --> JA

    GitHub -->|checkout| Jenkins
    Jenkins -->|validate| CP
    Jenkins -->|apply| CP
    Jenkins -->|plan| R2

    Sources --> D
    CP --> Sources

    style G fill:#e1f5ff
    style CP fill:#ffe1e1
    style R2 fill:#fff9c4
    style Jenkins fill:#e1ffe1
```

## Componentes Principais

### 1. Cloudflare Pages
- **Nome do projeto**: `aurora-social-site`
- **Output**: Todos os arquivos estáticos
- **Deploy**: Automático (Primeira execução via Terraform)
- **Site**: `https://aurora-social-site.pages.dev`

### 2. Cloudflare R2 (Backend)
- **Propósito**: Armazenar state do Terraform
- **Endpoint S3 compatível**: HTTPS
- **Credenciais**: Local/MCI no Jenkins
- **Nome do bucket**: `aurora-social-tfstate`

### 3. Jenkins
- **Agent**: Docker container
- **CI/CD Tools**: Git, Node.js, Wrangler, Terraform
- **Quality**: SonarQube, html-validate

---

```mermaid
flowchart LR
    subgraph GitHub
        G[GitHub Repo]
        GL[Git Hooks<br/>+ Branch Protection]
    end

    subgraph Jenkins
        P[Pipeline<br/>Jenkinsfile]
    end

    subgraph CI
        HTML[HTML Validate]
        SQ[SonarQube]
        TF[Terraform]
    end

    subgraph CD
        A[Approval]
        AI[Apply]
        WR[Wrangler Deploy]
    end

    G <--git push--> P
    P --> HTML
    P --> SQ
    P --> TF
    TF --> A
    A --> AI
    AI --> WR
```

## Remote State Configuration

```hcl
terraform {
  backend "s3" {
    bucket         = "aurora-social-tfstate"
    key            = "aurora-social/terraform.tfstate"
    region         = "auto"
    endpoint       = "https://ACCOUNT_ID.r2.cloudflarestorage.com"

    access_key     = "${env('R2_ACCESS_KEY_ID', '')}"
    secret_key     = "${env('R2_SECRET_ACCESS_KEY', '')}"

    skip_credentials_validation = true
    skip_region_validation       = true
    skip_requesting_account_id   = true
    skip_s3_checksum             = true
  }
}
```