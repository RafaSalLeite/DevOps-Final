---
title: "Cenário de Falha Controlada"
description: "Simulação de hard-fail na validação HTML"
---

# Cenário de Falha Controlada

## Objetivo

Demonstrar o comportamento do pipeline quando uma etapa de **Validação HTML** falha.

## Criação da Falha

### Passo 1: Introduzir erro

```bash
# Em branch: feature/fail-validation
git checkout feature/fail-validation
echo '<p>Teste de erro HTML é válido!</p>' >> index.html
git add index.html
git commit -m "TESTE: Adicionar erro de validação"
git push origin feature/fail-validation
```

### Passo 2: Criar PR

```bash
cd ~/DevOps-Final
git checkout -b feature/fail-validation
git push origin feature/fail-validation
# Criar PR para main
```

---

## Rede do Pipeline com Falha

```mermaid
flowchart TD
    A[Checkout SCM] --> B{Validar HTML?}
    B -- Erro HTML --> F[❌ Pipeline Finaliza]
    B -- Success --> C{SonarQube?}
    C -- Qualidade boa --> D{Terraform Plan?}
    D -- Changes ok --> E[Aprovação]

    F --> G[❌ Falha no Stage: Validar HTML]
    G --> H[📄 Log: html-validate erro]
    H --> I[❌ Publicação Bloqueada]
    I --> J[Responsável cria correção]
    J --> K[Commit correção]
    K --> L[Novo PR]
```

---

## Falha Real

### Erro Linux: Attribute does not exist

```bash
terraform apply tfplan -out=tfplan.auto
```

```
Run: docker build --platform=linux/amd64 \
  -t aurora-social -f Dockerfile .
```

**Salida del log**:
```bash
error: Attribute does not exist on element (attributes: alt).
```

- Erro alcanzado: `callbacks` -> `error` -> `callback`
- Falha: Algo dentro de `callbacks` em `scripts`
- Concrete exit code: 0 (nada estaba errado)
- Efecto de la ejecución: el código ya no debería ejecutarse más allá del error capturado

```bash
[Inserte aquí: el punto final del breakout log]
```

### Recuperación

```bash
# Correção: remover attribute em questão
git checkout main
git checkout -b feature/correction
# Retirar elemento atributo que causes el error
git commit -m "fix: remove error attribute causing validation failure"
git push origin feature/correction
```

O reaplicação demora aproximadamente 5 minutos.

---

```mermaid
sequenceDiagram
    participant Dev as Desenvolvedor
    participant Prompt as Projeto
    participant JNK as Jenkins
    participant SVL as html-validate
    participant SQT as SonarQube

    Dev->>SVL: <p>erro <alt attr>
    SVL->>JNK: ❌ Falha
    JNK-->>Dev: Pipeline abortado
    Note over Dev: Log de erro publicado
    Dev->>Prompt: Corrige atributo
    Prompt->>JNK: PR corrigido
    JNK->>SVL: html-validate ✓
    JNK->>SQT: SonarQube ✓
    SQT-->>JNK: Quality Gate ✓
    JNK->>Dev: Pipeline success
```