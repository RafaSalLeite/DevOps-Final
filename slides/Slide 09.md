---
title: "Medidas de Estabilização"
description: "Proteção de branch e aprovações no gitflow"
---

# Medidas de Estabilização

## Branch Protection Rules

### Branch `main`

```mermaid
flowchart TD
    A[Branch main] --> B[Proteções habilitadas]

    B --> C[✅ Merge via Pull Request]
    B --> D[✅ Aprovações obrigatórias]
    B --> E[✅ Checks não passam]
    B --> F[✅ Force push bloqueado]
    B --> G[✅ Requer update de branch]
    B --> H[✅ Desabilitar delete branch]

    C --> I[Flow GitOps]
    D --> I
    E --> I
    F --> I
    G --> I
    H --> I
```

## Configuração no GitHub

| Regra | Configuração |
|-------|--------------|
| **Merge restringido** | ✅ Pull Request |
| **Aprovações obrigatórias** | 1 revisor |
| **Requer status checks** | ✅ Pipeline Jenkins |
| **Branch nunca deletado** | ✅ Habilitado |
| **Force push bloqueado** | ✅ Habilitado |

---

## Pull Request Workflow

```mermaid
flowchart LR
    A[Dev] --> B[Crete Branch]
    B --> C[Commits]
    C --> D[Pull Request]
    D --> E[Code Review]
    E --> F[Approvals]
    F --> G[major Changes]
    G --> H[Main Branch]

    C -.-> I[Pipeline Execute]
    I --> J{Status Checks}
    J -- Pass --> E
    J -- Fail --> I
```

### Checks Ativos no PR

- ✅ HTML Validation
- ✅ SonarQube
- ✅ Terraform Plan
- ✅ Terraform Apply (manual)

---

## Checklist de PR

**Pré-merge**:

1. Código limpo e comentado
2. Build passando com pipeline
3. Aprovação de revisor
4. Merge request não conflita
5. Pipeline verificado com status verde

---

```mermaid
timeline
    title Timeline de Merge
    section Branch de Trabalho
        Create branch            : 08:00
        Write code               : 09:00
        Create PR                : 10:00
        Code review              : 11:00
        Request approval         : 11:30

    section Pipeline
        Pipeline start           : 11:31
        HTML validation          : 11:33
        SonarQube QC             : 11:37
        Terraform plan           : 11:40
        Manual approve           : 12:00
        Merge to main            : 12:05
```