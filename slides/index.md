# Deck de Apresentação — Aurora Social

Apresentação técnica do projeto final da disciplina de DevOps, desenvolvido por **Rafaela, Jade e Breno**.

## Estrutura

Este deck contém **15 slides** cobrindo todos os aspectos do projeto:

- **Slide 01**: Apresentação e visão geral
- **Slide 02**: Visão geral do projeto (equipe e descrição)
- **Slide 03**: Site das páginas (arquivos HTML)
- **Slide 04**: Deployment em produção com containers
- **Slide 05**: Estrutura completa do pipeline CI/CD
- **Slide 06**: Fluxo de branches e Pull Request
- **Slide 07**: Estágios de verificação (HTML, SonarQube, Terraform)
- **Slide 08**: Fluxo condicional de deploy
- **Slide 09**: Medidas de estabilização (branch protection)
- **Slide 10**: Documentação e containers (boas práticas)
- **Slide 11**: Diagrama de rede e infraestrutura completa
- **Slide 12**: Cenário de falha controlada (simulação)
- **Slide 13**: Lógica de controle vs feedback loops
- **Slide 14**: Detalhes da falha controlada (root cause)
- **Slide 15**: Conclusão e perspectivas

## Tecnologias Apresentadas

- **Cloudflare Pages**: `aurora-social-site`
- **Terraform**: Provider `cloudflare/cloudflare ~> 4.0`
- **Backend**: S3/HTTP com remote state (bucket R2)
- **Containers**: nginx:1.27-alpine
- **CI/CD**: Jenkins com Docker agent
- **Quality**: SonarQube + html-validate
- **Deploy**: Wrangler + Terraform apply

## Visualização

Este deck foi criado em **Markdown** com **Mermaid diagrams** para ilustrar:

- Fluxos de branches e pipelines
- Diagramas de sequência
- Tabelas comparativas
- Gráficos de progresso

## Links Úteis

- **Registros da entrega**: `../docs/entrega.md`
- **Quadro de tarefas**: `../docs/quadro-tarefas.md`
- **Repository**: DevOps-Final

---

**DevOps na Prática — Aurora Social**
*Rafaela, Jade e Breno - 2026*