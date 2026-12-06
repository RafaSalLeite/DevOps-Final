---
title: "Fluxo de Branches e Pull Request"
description: "Workflow GitOps com branches de produção e trabalho"
---

# Fluxo de Branches e Pull Request

## Estrutura de Branches

```mermaid
flowchart TD
    A[main] -->|Merge PR| B[Branch Trabalho]
    B -->|Alterações| C[Validações]
    C -->|Aprovado| F[Deploy em Produção]

    B -->|Correção| B
    F --> G[Aprovação Manual]
    G --> H[Terraform Apply]
    H --> I[Wrangler Deploy]
```

## Workflow GitFlow Simplificado

### 1. Commits (`main`)

```bash
git add .
git commit -m "Melhoria: adiciona nova seção ao projeto"
git push origin main
```

### 2. Branch Trabalho

```bash
git checkout -b feature/nova-secao
git add .
git commit -m "feat: nova seção na página inicial"
git push origin feature/nova-secao
```

### 3. Pull Request

- **Título**: `[PR] feat: nova seção na página inicial`
- **Descrição**: Detalhes sobre as mudanças
- **Revisor**: Solicitar revisão de código

### 4. Merge

```bash
# Aprovação do revisor
# Merged via Pull Request
```

---

```mermaid
gitGraph
    commit id: "c1"
    branch feature
    commit id: "c2" tag: "v1"
    checkout main
    merge feature id: "c3"
```

## Proteção de Branch

**main** deve ter:
- ✅ Merge com Pull Request apenas
- ✅ Aprovações obrigatórias
- ✅ Checks desabilitando o merge se falharem
- ✅ Proteção contra force push