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

O Terraform gerencia o projeto Cloudflare Pages. `plan` apenas calcula e mostra mudanças; `apply` executa as mudanças aprovadas. O state deve ficar em backend remoto configurado no Jenkins/Cloudflare, nunca no repositório. Uma alteração somente no HTML normalmente não muda o plano, pois o Terraform gerencia a infraestrutura e não o conteúdo publicado.

## Falha e aprendizado

Após uma execução bem-sucedida, introduzir deliberadamente uma falha de HTML que o `html-validate` detecte (por exemplo, remover o atributo `alt` de uma imagem adicionada em uma branch). Registrar o log e confirmar que as etapas de aprovação/apply/publicação não foram executadas. Depois corrigir o HTML em novo commit, repetir a pipeline e testar `index.html`, `projeto.html` e seus links.

O fluxo contínuo aparece na execução automatizada desde o commit até a publicação. O feedback frequente aparece no Pull Request, no HTML Validator, no SonarQube e no Terraform plan. O aprendizado com erros aparece na falha controlada, na análise do log e na correção antes de publicar.

