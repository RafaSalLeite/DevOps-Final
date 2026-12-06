---
title: "Páginas do Site"
description: "Estrutura dos arquivos HTML do site"
---

# Site das Páginas

## Arquivos HTML Principais

| Arquivo | Descrição |
|---------|-----------|
| `index.html` | Página inicial do site |
| `projeto.html` | Detalhes sobre o projeto "Rede que Alimenta" |
| `participar.html` | Informações sobre formas de participação |

## Estrutura de Dados

```html
<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <title>Aurora Social | Início</title>
  <link rel="stylesheet" href="css/style.css">
</head>
<body>
  <header class="site-header">
    <nav>
      <a href="index.html">Aurora<span>Social</span></a>
      <div class="nav-links">
        <a href="index.html">Início</a>
        <a href="projeto.html">Nosso projeto</a>
        <a href="participar.html">Participar</a>
      </div>
    </nav>
  </header>
  <main>
    <!-- Conteúdo principal -->
  </main>
  <footer>...</footer>
</body>
</html>
```

## Características

- **Acessibilidade**: atributos ARIA fornecidos
- **Responsividade**: meta viewport configurado
- **SEO**: meta description e título definidos
- **CSS**: styles.css externo para separação de responsabilidades