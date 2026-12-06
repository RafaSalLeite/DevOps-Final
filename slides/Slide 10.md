---
title: "Documentação e Containers"
description: "Documentação técnica e boas práticas de containerização"
---

# Documentação e Containers

## Documentação Obrigatória

### `docs/entrega.md`

```markdown
# Registro da entrega

## Integrantes
Rafaela, Jade e Breno.

## Explicação técnica
- Docker executa Nginx para servir arquivos estáticos
- Porta 8080 mapeada para 80 do container
- Jenkins valida HTML, executa SonarQube, aprova Terraform, aplica e deploya

## Terraform gerencia Cloudflare Pages
`terraform plan` consulta state remoto e compara com configuração
`terraform apply` executa plano selecionado
State armazenado em bucket privado R2
```

### `README.md`

```markdown
# DevOps na Prática — Aurora Social

Projeto final da disciplina de DevOps, desenvolvido por Rafaela, Jade e Breno.

## Como executar localmente
```bash
docker compose up --build
```

Acesse <http://localhost:8080>.
```

---

## Containerização Eficiente

### `.dockerignore`

```dockerignore
# Versionamento de estado
*.tfstate
*.tfplan

# Documentação
docs/
*.md

# Dependências
node_modules/
```

### Políticas de Imagens Base

- **Imagem**: `nginx:1.27-alpine`
- **Por que Alpine**:
  - Légya (~5MB vs ~140MB)
  - Segurança aumentada
  - Compilado mínimo
- **Composição**: Computador inteiro em uma camada

---

```mermaid
flowchart LR
    D[Deploy no Docker<br/>localhost:8080] --> E[Container de Produção<br/>Cloudflare Pages]
```

## Boas Práticas Documentadas

| Prática | Documentação |
|---------|--------------|
| Segredos não versionados | ❌ `*secrets*` no Git |
| State remoto no R2 | ✅ Infraestrutura gerenciada |
| Build+Test+Deploy automático | ✅ Pipeline Jenkins |
| Revisão de código | ✅ Pull Request + Aprovações |
| Staging antes de produção | ✅ Terraform Plan + Aprove |