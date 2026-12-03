# Registro da entrega

## Integrantes

Rafaela, Jade e Breno.

## Links

- Repositório GitHub: `PREENCHER`
- Site publicado: `PREENCHER`
- Pull Request revisado: `PREENCHER`
- Quadro de tarefas: `PREENCHER`

## Evidências a anexar

- Captura do quadro com as três colunas.
- Captura do PR, comentário do revisor e merge.
- Pipeline com execução bem-sucedida.
- Pipeline com falha na validação e log da mensagem.
- Pipeline posterior à correção, comprovando que a publicação ocorreu.
- Quality Gate do SonarQube.
- `terraform plan` sem salvar o arquivo do plano no Git.

## Explicação técnica

O Docker executa o Nginx para servir os arquivos estáticos. A porta `8080` do computador é direcionada para a porta `80` do contêiner. Como o site não possui banco de dados, não há volume de aplicação; o código é copiado para a imagem durante o build.

O Jenkins obtém o código pelo SCM, valida o HTML, executa o SonarQube, espera o Quality Gate, valida e cria o plano Terraform, pede aprovação manual, aplica a infraestrutura e só então publica com Wrangler. Qualquer etapa com erro interrompe o fluxo antes da publicação.

O Terraform gerencia o recurso **Cloudflare Pages Project**, que representa o projeto de hospedagem `aurora-social-site`. `terraform plan` apenas consulta o state remoto e compara a configuração declarada com a infraestrutura real, exibindo o que seria criado, alterado ou destruído. `terraform apply` executa o plano previamente revisado e aprovado. O state é preservado remotamente em um bucket privado Cloudflare R2, configurado como backend S3 pelo Jenkins; credenciais e state não são versionados no Git. Uma alteração somente em HTML normalmente não muda o plano, pois o Terraform controla o recurso de infraestrutura, enquanto o Wrangler publica o conteúdo estático no projeto já existente.

### Configuração manual única do Cloudflare

Antes da primeira pipeline, criar um bucket **R2** privado para o state (por exemplo, `aurora-social-tfstate`) e uma API Token do Cloudflare. O token precisa das permissões de edição para **Account > Cloudflare Pages** e **Account > Workers R2 Storage**. Em R2, criar também uma chave de acesso S3 API para o Jenkins. O bucket é a exceção ao gerenciamento desta entrega: ele precisa existir antes para que o Terraform possa armazenar seu próprio state remoto.

No Jenkins, cadastrar os segredos `cloudflare-api-token`, `cloudflare-account-id`, `r2-access-key-id` e `r2-secret-access-key`; editar `TF_STATE_BUCKET` no `Jenkinsfile` com o nome do bucket R2. A primeira execução criará o projeto Pages pelo Terraform. Não criar um Worker ou Pages manualmente: depois do `apply`, o Wrangler realiza apenas o deploy dos arquivos para o projeto gerenciado.

## Falha e aprendizado

Após uma execução bem-sucedida, introduzir deliberadamente uma falha de HTML que o `html-validate` detecte (por exemplo, remover o atributo `alt` de uma imagem adicionada em uma branch). Registrar o log e confirmar que as etapas de aprovação/apply/publicação não foram executadas. Depois corrigir o HTML em novo commit, repetir a pipeline e testar `index.html`, `projeto.html` e seus links.

O fluxo contínuo aparece na execução automatizada desde o commit até a publicação. O feedback frequente aparece no Pull Request, no HTML Validator, no SonarQube e no Terraform plan. O aprendizado com erros aparece na falha controlada, na análise do log e na correção antes de publicar.

