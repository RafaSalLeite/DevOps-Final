---
title: "Lógica de Controle versus Feedback Loops"
description: "Queried Observations and Observability"
---

# Lógica de Controle vs Feedback Loops

## Objetivo

Compreender a diferença entre **lógica de controle** (processo iterativo) e **feedback loops** (observação contínua).

## Queried Observations

```mermaid
flowchart TB
    subgraph Lógica de Controle [Processo Iterativo]
        A[Início de Pipeline] --> B[Validar HTML]
        B --> C{Validar HTML?}
        C -- No --> D[Registrado
        D --> E[Pipeline Abortado]
        C -- Yes --> F{Validar SonarQube?}
        F -- No --> G[Registrado]
        G --> H[Pipeline Abortado]
        F -- Yes --> I{Executar Terraform Plan?}
        I -- No --> J[Registrado]
        J --> K[Pipeline Abortado]
        I -- Yes --> L{Aprovação Manual?}
        L -- No --> M[Registrado]
        M --> N[Pipeline Pausado]
        L -- Yes --> O{Apply Terraform?}
        O -- No --> P[Registrado]
        P --> Q[Pipeline Abortado]
        O -- Yes --> R[Deploy Wrangler]
        R --> S[Pipeline Executed on Commit]
    end

    subgraph Feedback Loops [Feedback Contínuo]
        T{Atualizar?} -->|Sim| U[Registro]
        U --> V[Pipeline Continua]
        W[Próximo PR] --> X[Novo Pipeline]
    end

    S --> T
    X -.-> V
```

---

## Telas de Observação

### 1. GitHub PR
- **Status**: Checks (✓/✗) atualizados via webhook
- **Approvals**: Aprovações pendentes/efetuadas
- **Rastreabilidade**: Log completo de commits

### 2. Jenkins Console
```bash
[Pipeline] Started by user Rafaela
[Pipeline] Stage: Validar HTML
[Pipeline] html-validate command finished
[Pipeline] stage: SonarQube
[Pipeline] ✅ Success

At Today 14:30:01
[Pipeline] ✅ Pipeline executada
✔ Commit source branch verified
```

### 3. SonarQube
- **Coverage**: % cobertura
- **Bugs/Vulnerabilities**: Contagem, link
- **Non-compliance**: Regras quebradas
- **Quality Gate**: Status (Green/Yellow/Red)

---

## Controle de Qualidade

### Ações Antecipadas

| Entrada | Ferramenta | Saída |
|---------|------------|-------|
| Código | Git hooks | Pre-commit check |
| Envio | init | Validar syntax |
| SonarQube | Scanner | Quality Gate |
| Terraform | Plan | Changes plan |

### Lançadores de Decisões

```mermaid
flowchart LR
    commit[Código] --> git_hook[Git Hook]
    pull[Pull Request] --> jenkins[Jenkins Pipeline]
    run[Execução Pipeline] --> result[Resultados]

    result -->|All Pass| deploy[Deploy]
    result -->|Fail| feedback[Correção]

    feedback --> commit

    style git_hook fill:#ffe1e1
    style jenkins fill:#e1ffe1
    style deploy fill:#e1f5ff
    style feedback fill:#fff9c4
```