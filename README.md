# DevOps na Prática — Aurora Social

Projeto final da disciplina de DevOps, desenvolvido por **Rafaela, Jade e Breno**.

## Site

Site estático de uma organização social fictícia:

- `index.html`: página inicial
- `projeto.html`: página sobre o projeto
- `participar.html`: página com formas de participação
- `css/style.css`: estilos

## Como executar localmente

```bash
docker compose up --build
```

Acesse <http://localhost:8080>.

## Fluxo de entrega

1. Criar uma branch para a melhoria.
2. Fazer commits pequenos e claros.
3. Abrir Pull Request e solicitar revisão.
4. Executar a pipeline Jenkins.
5. Corrigir qualquer falha antes da publicação.
6. Aprovar o Terraform e publicar com Wrangler.

## Variáveis e segredos

Não coloque tokens, senhas, `terraform.tfstate` ou planos no repositório. Configure no Jenkins:

- `CLOUDFLARE_API_TOKEN`
- `CLOUDFLARE_ACCOUNT_ID`
- `R2_ACCESS_KEY_ID`
- `R2_SECRET_ACCESS_KEY`
- `SONAR_TOKEN`

O projeto Cloudflare Pages é criado pelo Terraform. Antes da primeira pipeline, crie somente o bucket privado R2 para o state e informe seu nome em `TF_STATE_BUCKET` no `Jenkinsfile`. Preencha `wrangler.toml` com o mesmo nome definido em `CF_PAGES_PROJECT`.

## Checklist da entrega

- [ ] Criar repositório no GitHub e adicionar o link em `docs/entrega.md`
- [ ] Criar quadro com as tarefas e responsáveis
- [ ] Criar branch de melhoria
- [ ] Abrir PR e obter comentário de revisão
- [ ] Configurar Jenkins, agente Docker e SonarQube
- [ ] Executar pipeline com sucesso
- [ ] Registrar Quality Gate
- [ ] Registrar `terraform plan`
- [ ] Publicar e testar as duas páginas
- [ ] Executar uma falha real de validação, registrar evidências e corrigir
