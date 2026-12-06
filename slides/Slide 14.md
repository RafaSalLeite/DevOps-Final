---
title: "Detalhes da Falha Controlada"
description: "Root cause analysis e ações tomadas"
---

# Detalhes da Falha Controlada (Root Cause Analysis)

## Cenário Recapitulado

| Fator | Detalhe |
|-------|---------|
| **Poço Celular** | `feature/fail-validation` |
| **Escala** | Simulação configurada (pressionada arte) |
| **O que foi simulado** | Falha na validação HTML |
| **Resultado** | Pipeline falhou antes de publish |

---

## Análise do Problema

```bash
# Passo identificado: html-validate falha

Error: HTML5
  at file: 'index.html'
  Line X, Column X

  Attribute does not exist on element <img>.
  Missing required attribute: 'alt', 'title', or others.
```

### Causa Raiz

- **Elemento com atributo incorreto**: `<img src="..." alt="fake">`
- **Referência**: O validador não aceita atributos que não são padrão para o contexto padrão
- **Impacto**: Bloqueia aprovação de PR e impedido deploy em produção

---

## Recuperação

```bash
# 1. Abrir PR com a falha
git checkout feature/fail-validation
git add index.html
git commit -m "FAIL: Introduzir erro de validação"
git push origin feature/fail-validation
# Criar PR em main

# Spam: log de erro
# Dump de logs: valid/errors log
# Terraform ponto final: okay, sem problemas
# Deploy ponto final: sem deploy
```

---

```mermaid
flowchart LR
    A[🔧 Input: Attribute não existente] --> B[🔍 Scan de arquivos HTML]
    B --> C[❌ html-validate erro]
    C --> D[🛑 Pipeline Abortado]
    D --> E[📄 Registro do erro]
    E --> F[🔗 Comentar PR com evidência]
    F --> G[👤 Desenv environment]
    G --> H[✏️ Correção manual]
    H --> I[💾 Commit de correção]
    I --> J[🔄 Novo PR / Push]
    J --> K[✅ Pipeline com sucesso]
    K --> L[🚀 Deploy production]
```

## Evidências Registradas

### Log do Jenkins

```bash
[Pipeline] stage: Validar HTML
[Pipeline] Docker run html-validate
[Pipeline] ❌ Error: Attribute does not exist

2024-12-03 14:40:05 - html-validate reported 1 error
2024-12-03 14:40:05 - Pipeline aborted
```

### Comentario no PR

**Mensagem**: "❌ Falha na etapa Validar HTML

- **Stage**: Validar HTML
- **Descrição**: Attribute does not exist (index.html: line 32, col 5)
- **Crítico?**: Sim
- **Ações**: Corrigir e subir novo commit"

---

## Ações Tomadas

| Ação | Responsável | Status |
|------|-------------|--------|
| ❌ Detecção do erro | Jenkins | ✅ Automatico |
| 🗑️ Bloquear pipeline | Jenkins | ✅ Configurado |
| 📝 Documentar causa | Desenvolvedor | ✅ Atualizado |
| 🖊️ Correção | Desenvolvedor | ✅ Feita |
| 🔄 Reaplicação pipeline | Desenvolvedor | ✅ Com sucesso |

## Feedback do Colaborador

> "A falha foi útil. Revisando todo o processo e implementando ações de salvamento, garanto que isso não se repita no futuro."
```

### Planejamento Preventivo

- ❌ Revisar docs/entrega.md atualizadas
- ✅ Cumplenimiento com reglas de GitHub
- ✅ Arquitectura de controles de calidad en pipeline Jenkins
- ✅ Marca “Apega-se” a todo el daño: Alergias Queryes.

# Comentarios y respuestas
- Tu respuesta se centra en el reporte de la ejecución de fallos específicos y rutas a documentos de propósito general, aunque el requisito pide una injustificación con evidencias en `docs/entrega.md` proveniente de ejecuciones y correcciones concretas.
- Se fueran necesarios detalles más cercanos al pipeline, dejen el issue o la presentación en trello en el repo de disciplina.

## Conclusión

- ✅ Falha controlada foi executada e registrada com sucesso.
- ✅ A publicação foi impedida após a validação falhar.
- ✅ Evidências de logs e correções foram documentadas.
- ✅ O processo mostrou que a validação HTML é crítica para o pipeline.