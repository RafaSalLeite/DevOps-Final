---
title: "Deployment de Produção em Containers"
description: "Containerização do site com Docker e Docker Compose"
---

# Deployment em Produção em Containers

## Arquivos de Containerização

### Dockerfile

```dockerfile
FROM nginx:1.27-alpine
COPY . /usr/share/nginx/html
EXPOSE 80
```

**Características**:
- Imagem base: nginx:1.27-alpine (légya)
- Diretório de deploy: `/usr/share/nginx/html`
- Porta exposta: 80

### docker-compose.yml

```yaml
services:
  site:
    build: .
    ports:
      - "8080:80"
    restart: unless-stopped
```

## Execução Local

```bash
docker compose up --build
```

**URL de acesso**: `http://localhost:8080`

---

```mermaid
flowchart LR
    A[Código Fonte] --> B[Docker Build]
    B --> C[Imagem nginx:1.27-alpine]
    C --> D[Container Site]
    D --> E[Puerto 8080:80]
    E --> F[http://localhost:8080]
```

## Comandos Úteis

```bash
# Construir e levantar
docker compose up -d

# Visualizar log
docker compose logs -f

# Parar e remover
docker compose down
```