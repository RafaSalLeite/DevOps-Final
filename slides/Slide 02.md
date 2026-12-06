---
title: "Visão Geral do Projeto"
description: "Descrição da aplicação e seus integrantes"
---

# Visão Geral do Projeto

## Equipe

| Integrante | Papel |
|------------|-------|
| Rafaela | Engenharia e DevOps |
| Jade | Infraestrutura e CI/CD |
| Breno | Qualidade e Testes |

## Descrição do Projeto

**Aurora Social** é um site estático para uma organização social fictícia que:

- Conecta voluntários a iniciativas comunitárias
- Gerencia o projeto "Rede que Alimenta"
- Oferece múltiplas formas de participação

## Armazenamento do State

O estado do Terraform é armazenado no **Cloudflare R2**:
- Digestão remota para segurança
- Versionamento do estado
- Integração com Jenkins para deploy automatizado

---

```mermaid
flowchart TD
    A[Equipe Aurora Social] --> B[Rafaela]
    A --> C[Jade]
    A --> D[Breno]

    B --> E[DevOps & Engenharia]
    C --> F[Infraestrutura & CI/CD]
    D --> G[Qualidade & QA]
```