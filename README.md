# P4 — DevOps na prática: da alteração à publicação
## Guia de execução, evidências e apresentação

**Disciplina:** DevOps — Prof. Thiago Bergamaschi  
**Equipe:** [integrante 1] e [integrante 2]  
**Projeto sugerido:** Aurora Social (site estático). Se vocês já têm um site, preservem os arquivos dele e adaptem a pasta site/ sem sobrescrever o repositório.

Este guia acompanha o ZIP P4-base.zip. É uma implementação proposta baseada no enunciado P4 e nas aulas; não é uma execução já realizada. Os prints precisam ser produzidos pela dupla no ambiente real. O arquivo Modelo_Entrega_P4.md é o documento para preencher com essas evidências.

## 1. O que entregar e em que ordem fazer

1. Criar quadro Kanban e distribuir tarefas.
2. Preparar os arquivos, publicar no GitHub e fazer melhoria em branch com revisão real.
3. Preparar Jenkins, agente Docker e SonarQube.
4. Configurar credenciais e Cloudflare.
5. Executar pipeline inicial com sucesso, aprovar o plano e abrir as duas páginas.
6. Criar erro de HTML controlado, executar pipeline, documentar interrupção.
7. Corrigir com outro commit, executar novamente, testar o site e o state.
8. Preencher documento, reunir evidências, ensaiar apresentação e enviar pelo Teams.

Fluxo: GitHub → Jenkins (SCM → HTMLHint → SonarQube/Quality Gate → Terraform validate/plan → aprovação → apply → Wrangler) → Cloudflare Pages → teste manual.

### Pré-requisitos

Docker Desktop iniciado (modo Linux containers) ou Docker Engine no Linux; Git, Node.js 22 LTS compatível com Wrangler, conta GitHub de cada integrante e uma conta Cloudflare com e-mail verificado. No Windows use PowerShell; os comandos Docker e Git abaixo são de uma linha e também funcionam em Bash, salvo indicação. Não execute comandos com placeholders sem substituí-los. Não use tokens em prints, código, commits ou terminal compartilhado. Não apague os volumes das aulas.

## 2. Quadro de tarefas — Aula 2

No GitHub, entre em Projects → New project → Board. Nomeie P4 DevOps – Aurora Social. Configure Status com A fazer, Em andamento e Concluído. Adicione os dois membros (Settings/Manage access) e atribua as tarefas. Se necessário use Issues para permitir responsáveis.

| Tarefa | Responsável sugerido |
|---|---|
| Preparar site inicial e segunda página | Integrante 1 |
| Melhorar navegação e abrir PR | Integrante 1 |
| Revisar PR e solicitar ajuste | Integrante 2 |
| Configurar Docker, Jenkins e agente | Integrante 2 |
| Configurar SonarQube e Quality Gate | Integrante 2 |
| Configurar Terraform e Cloudflare | Integrante 1 |
| Executar pipeline inicial e testes | Ambos |
| Provocar falha e registrar log | Integrante 1 |
| Corrigir erro em novo commit | Integrante 2 |
| Documentar e apresentar | Ambos |

Mova cada cartão conforme a execução. **PRINT 01:** quadro com colunas, tarefas, responsáveis; tire um inicial e outro final se possível. Mostre itens concluídos somente após fazê-los.

## 3. Git, GitHub e melhoria — Aulas 3 e 4

Crie um repositório GitHub vazio (sem README automático). Em Settings → Collaborators, convide o colega e aguarde aceitar. Cada integrante deve usar sua própria conta e configurar seu Git local.

Extraia o ZIP em uma pasta nova. Não inclua o ZIP dentro do Git. No Jenkinsfile, substitua aurora-social-p4-troque por nome único, minúsculo, por exemplo aurora-social-p4-grupo26. Não crie o projeto pelo painel Cloudflare; será criado pelo Terraform. Se já existe projeto Terraform da aula, veja seção 7 antes de executar.

No terminal dentro da pasta extraída:
```bash
git init
git branch -M main
git config user.name "Seu nome"
git config user.email "Seu e-mail do GitHub"
npm install
npm test
git status
git add .
git commit -m "chore: prepara site e pipeline DevOps"
git remote add origin https://github.com/SEU-USUARIO/SEU-REPO.git
git push -u origin main
```
O npm install gera package-lock.json; ele precisa estar no Git para npm ci funcionar. Se o repositório existe, clone-o e copie apenas os arquivos necessários, usando o mesmo fluxo de commits sem git init ou remote add duplicados.

**PRINT 02:** árvore do repositório (Jenkinsfile, package.json, lock, infra, site, .gitignore, sonar-project.properties).

Integrante 1:
```bash
git switch -c feature/melhorar-navegacao
```
Edite site/sobre.html: acrescente um parágrafo explicando como participar e mantenha o link de retorno. Execute:
```bash
npm test
git add site/sobre.html
git commit -m "feat: inclui orientações de participação"
git push -u origin feature/melhorar-navegacao
```
No GitHub → Compare & pull request; base main, compare feature/melhorar-navegacao. Descreva o que mudou e como testou. Em Reviewers selecione o colega. Integrante 2, com sua própria conta: Files changed → Review changes → deixe comentário real (por exemplo, pedir que o texto indique onde voltar ao início), escolha Request changes ou Comment. Integrante 1 ajusta, testa, faz novo commit e push na mesma branch. Integrante 2 revisa novamente e aprova. Clique Merge pull request → Confirm merge. Não use squash se quiser preservar cada commit no histórico principal.

**PRINT 03:** PR com título, base e branch. **PRINT 04:** comentário/revisão com nomes e ajuste. **PRINT 05:** PR merged e histórico de commits. O comentário precisa ser real, não criado pelo autor como se fosse do colega.

## 4. Docker e Jenkins — Aulas 6 e 7

Se já têm Jenkins/Sonar/agent das aulas, podem reaproveitar. Confira docker ps -a, docker volume ls e docker network ls. Se os nomes/portas coincidem, não crie contêiner duplicado; use os existentes nessa mesma rede ou pare os antigos sem remover volumes. A alternativa abaixo cria ambiente dedicado P4.

```bash
docker network create p4-net
docker volume create p4-jenkins-home
docker volume create p4-sonar-data
docker volume create p4-sonar-extensions
docker volume create p4-sonar-logs
docker volume create p4-agent-work
docker volume create p4-tfstate
docker run -d --name p4-jenkins --network p4-net -p 127.0.0.1:8081:8080 -v p4-jenkins-home:/var/jenkins_home jenkins/jenkins:lts
docker run -d --name p4-sonar --network p4-net -p 127.0.0.1:9000:9000 -v p4-sonar-data:/opt/sonarqube/data -v p4-sonar-extensions:/opt/sonarqube/extensions -v p4-sonar-logs:/opt/sonarqube/logs sonarqube:community
docker build -f Dockerfile.agent -t p4-agent:local .
docker ps
```

O SonarQube simples utiliza banco embutido para laboratório, não recomendado para produção. Aguarde a inicialização (docker logs p4-sonar, sem expor credenciais). Se houver falta de memória ou vm.max_map_count, ajuste o ambiente Docker/WSL conforme o erro e documentação oficial; não desative verificações de segurança indiscriminadamente.

Abra http://localhost:8081. Obtenha a senha inicial privadamente:
```bash
docker exec p4-jenkins cat /var/jenkins_home/secrets/initialAdminPassword
```
Instale Suggested plugins, crie usuário admin próprio. Manage Jenkins → Plugins → Available: confira Git, Pipeline, Pipeline: Stage View, Credentials Binding e instale SonarQube Scanner for Jenkins. Reinicie se solicitado.

### 4.1 Criar agente real

Manage Jenkins → Nodes → New Node. Nome p4-agent, Permanent Agent. Number of executors 1, Remote root directory /home/jenkins/agent, Labels p4-linux, Usage Only build jobs with label expressions matching this node, Launch method Launch agent by connecting it to the controller. Salve e abra o nó. Copie o secret gerado sem print. Usaremos WebSocket: não precisa publicar porta 50000.

Terminal PowerShell 7.1+ (o segredo é lido sem aparecer na tela):
```powershell
$secret = Read-Host "Secret do agente" -MaskInput
docker run -d --name p4-agent --network p4-net -v p4-agent-work:/home/jenkins/agent -v p4-tfstate:/home/jenkins/tfstate p4-agent:local -url http://p4-jenkins:8080 -secret $secret -name p4-agent -webSocket -workDir /home/jenkins/agent
Remove-Variable secret
```
Bash: use read -rs secret; depois o mesmo docker run com "$secret"; unset secret. O secret do agente fica no ambiente privado do Docker; não compartilhe docker inspect completo. Se o nó não conectar, consulte docker logs p4-agent e verifique nome, secret, rede, URL interna e horário.

```bash
docker exec p4-agent node -v
docker exec p4-agent npm -v
docker exec p4-agent terraform -version
docker exec p4-agent git --version
docker exec p4-agent sh -c 'test -w /home/jenkins/tfstate && echo state-ok'
```

**PRINT 06:** docker ps com três contêineres. **PRINT 07:** Jenkins Nodes com p4-agent online. Opcional: versões e docker volume ls (sem conteúdo do state).

| Componente | Imagem e finalidade | Porta / volume |
|---|---|---|
| p4-jenkins | jenkins/jenkins:lts, controlador | host 8081 → container 8080; p4-jenkins-home guarda jobs, configurações e credenciais |
| p4-agent | p4-agent:local, executa git, Node/npm, Terraform e scanner | WebSocket interno; p4-agent-work guarda workspace; p4-tfstate guarda state fora do checkout |
| p4-sonar | sonarqube:community, análise estática | host 9000 → container 9000; três volumes preservam dados, extensões, logs |

A rede p4-net permite comunicação por nome de contêiner. localhost dentro do agente não aponta para o host. Se utilizarem o ambiente antigo, adaptem URL interna e label sem jamais apagar o state. Não use docker compose down -v, docker volume prune ou terraform destroy durante a entrega.

## 5. SonarQube — Aula 8 e documentação MedScan

Abra http://localhost:9000 e entre (primeiro acesso usual admin/admin; altere a senha). Projects → Create project → Local project/manual; key aurora-social-p4 (igual a sonar-project.properties), display name Aurora Social P4, branch main; use Quality Gate padrão. Caso reutilize o projeto de aula, ajuste projectKey. Em My Account → Security gere User Token ou Project Analysis Token com permissão de análise para esse projeto.

No Jenkins: Manage Jenkins → Credentials → System → Global → Add Credentials. Kind Secret text, ID sonar-token, Secret = token. No Manage Jenkins → System → SonarQube servers/ installations, Add SonarQube: Name SonarServer, Server URL http://p4-sonar:9000, authentication token sonar-token. No Manage Jenkins → Tools → SonarQube Scanner installations: Name sonar-scanner, Install automatically, escolha versão compatível com o servidor. Salve.

A pipeline usa withSonarQubeEnv e scanner real. A opção sonar.qualitygate.wait=true faz o scanner aguardar o resultado e falhar se o gate reprovar; não é mera consulta e não precisa webhook nesse modo. timeout=300 limita a espera. Não invente cobertura: site estático é analisado conforme regras aplicáveis e HTMLHint não mede cobertura.

**PRINT 08:** Jenkins configuração SonarServer (sem token). **PRINT 09:** depois do build, painel Overview do projeto com Quality Gate, métricas, nome e data; registre o resultado real.

## 6. Cloudflare Pages

Entre em https://dash.cloudflare.com, valide e-mail, abra Workers & Pages. Copie Account ID em Account details. Perfil → API Tokens → Create Token → Custom token; permissão Account / Cloudflare Pages / Edit, restrita à conta usada. Não crie Pages manualmente se o Terraform ainda não o gerencia.

No Jenkins → Credentials, crie dois Secret text:
- cloudflare-token: token com Pages Edit.
- cloudflare-account-id: Account ID da conta.

IDs devem ser exatamente os do Jenkinsfile. O Terraform lê CLOUDFLARE_API_TOKEN e TF_VAR_account_id; Wrangler recebe CLOUDFLARE_API_TOKEN e CLOUDFLARE_ACCOUNT_ID. Token não é variável escrita no repositório. Nunca tire print da criação do secret.

## 7. Terraform — Aula 9, slides 15–24 e 27

infra/providers.tf declara provider cloudflare 5.x; variables.tf declara parâmetros; main.tf gerencia cloudflare_pages_project.site (projeto, conta e branch main), com output URL. O Jenkinsfile faz fmt -check, init, validate e plan salvo, aguarda aprovação e aplica exatamente esse plano. O state fica em /home/jenkins/tfstate/aurora-social.tfstate (volume p4-tfstate), fora do workspace Git. O plano temporário infra/p4.tfplan é apagado no post; não arquivar como artefato.

Se o projeto já foi criado com Terraform da aula, preservem o state original e usem o mesmo nome e endereço de recurso; migrem o state para o volume antes de qualquer apply (com backup privado). Exemplo, somente se o agente e estado correspondente existirem e não houver estado novo no destino:
```bash
docker cp caminho/terraform.tfstate p4-agent:/tmp/state-migracao
docker exec p4-agent sh -c 'test ! -e /home/jenkins/tfstate/aurora-social.tfstate && cp /tmp/state-migracao /home/jenkins/tfstate/aurora-social.tfstate && rm /tmp/state-migracao'
```
Se a cópia não tiver permissão de leitura, ajuste o arquivo no host antes de copiar ou peça auxílio. Se já houver state nesse volume, não sobrescreva. Se houver projeto manual sem state, precisa importação correta ou nome novo; não tente aplicar plano duplicado. Não aprove plano com remoção ou mudança inesperada.

- init: instala provider.
- validate: verifica configuração.
- plan: prevê mudanças, não as aplica.
- apply: executa mudanças aprovadas e atualiza state.
- state: associação entre configuração e recurso real. Perder state pode causar recriação/conflitos.
- Wrangler: publica HTML/CSS no Pages; não cria a infraestrutura nesta solução.
- HTML não é atributo do recurso Pages; mudar o HTML normalmente resulta em No changes no Terraform, mas Wrangler ainda publica a nova versão.

O .terraform.lock.hcl deve ser versionado após o primeiro init bem-sucedido, preferencialmente gerado localmente com terraform init -backend=false na pasta infra, sem credenciais. Nunca versione .terraform/, *.tfstate, *.tfplan, *.tfvars, .env ou node_modules. Confira git status antes do commit.

## 8. Configurar a pipeline e executar o primeiro sucesso

Jenkins dashboard → New Item → nome P4-Aurora-Social → Pipeline → OK.
Pipeline → Definition Pipeline script from SCM; SCM Git; Repository URL HTTPS do GitHub; Credentials somente se privado (Username with password, use token apropriado como senha); Branch Specifier */main; Script Path Jenkinsfile. Save. A pipeline já aponta para o label p4-linux. Não cole apenas código echo na interface.

Clique Build Now. Abra o número do build → Console Output. Confira SCM (commit), HTMLHint (npm test), SonarQube (scanner e gate), Terraform (validate e plan). Na aprovação, leia resumo: se criar somente um Pages, continue; se já existir state, pode informar No changes. Clique Proceed/Aprovar na etapa de input; se houver alteração inesperada clique Abort e investigue. Terraform apply e Wrangler devem concluir.

**PRINT 10:** Pipeline em espera de aprovação e resumo do plan (oculte valores sensíveis). **PRINT 11:** console com validate e resultado plan. **PRINT 12:** Stage View inicial verde e Finished: SUCCESS (build número visível). **PRINT 13:** console com deploy Wrangler e URL publicada. **PRINT 14:** painel Cloudflare Workers & Pages com deployment em produção.

Abra a URL real do output (não suponha domínio), navegue e faça:
- Página inicial, título e estilo visíveis.
- Clique Conheça o projeto; confirme sobre.html e texto da melhoria.
- Clique Voltar à página inicial; confirme index.html.
- Atualize a página (Ctrl+F5) e registre o resultado.
**PRINT 15:** navegador na home com barra de endereço. **PRINT 16:** segunda página com URL e link voltar. Se necessário print separado após retornar.

## 9. Falha proposital sem tocar infraestrutura (obrigatório)

Somente DEPOIS do sucesso inicial. Não desative credenciais nem apague volumes. Em laboratório, crie branch:
```bash
git switch main
git pull origin main
git switch -c teste/falha-html
```
Abra site/index.html. Altere apenas <h1>Aurora Social</h1> para <H1>Aurora Social</H1>. A regra tagname-lowercase da configuração HTMLHint deve reprovar essa alteração. Execute npm test localmente para confirmar a mensagem; não prossiga se não falhar.
```bash
npm test
git add site/index.html
git commit -m "test: introduz violação HTML para demonstrar bloqueio"
git push -u origin teste/falha-html
```
Abra PR identificado como experimento controlado e faça merge com acordo do colega para o Jenkins ler main. Não altere regras para aceitar o erro. Build Now. A etapa HTMLHint deve ficar vermelha e SonarQube/Terraform/Wrangler puladas. O deploy anterior deve continuar disponível. **PRINT 17:** Stage View com falha e etapas skipped. **PRINT 18:** Console Output com regra tagname-lowercase, arquivo/linha e Finished: FAILURE. **PRINT 19:** etapa Publicar Cloudflare não executada e, se possível, painel de deployments mostrando que não houve publicação nova. Não publique o erro manualmente.

## 10. Correção e nova execução

O outro integrante pode clonar/puxar main e corrigir, com identidade própria:
```bash
git switch main
git pull origin main
git switch -c fix/corrigir-html
```
Restaure <h1>Aurora Social</h1>. Se quiser evidenciar versão nova, inclua texto válido discreto, por exemplo "Página revisada pela equipe". Então:
```bash
npm test
git add site/index.html
git commit -m "fix: corrige caixa das tags HTML"
git push -u origin fix/corrigir-html
```
Abra PR e faça merge após revisão. Build Now → verifique etapas → aprove plano (esperado No changes se só HTML mudou) → apply → Wrangler → Finished: SUCCESS. Abra URL, teste links novamente e confira nova versão.
**PRINT 20:** histórico/PR da correção. **PRINT 21:** pipeline corrigida verde, build distinto. **PRINT 22:** console Terraform No changes e deploy concluído. **PRINT 23:** site corrigido e navegação testada. **PRINT 24:** quadro final.

## 11. Checklist e organização das evidências

No Windows use Win+Shift+S para recortar janela; Linux use ferramenta Captura de tela. Salve PNG, nomeie 01-quadro.png, 02-repositorio.png etc. Não fotografe a tela com celular. Inclua contexto suficiente (nome projeto, build, data, status, endereço). Não capture token, senha, estado bruto, plano salvo, cabeçalho autenticado ou credenciais. Se houver dados sensíveis, recorte/mascare antes de anexar; nunca compartilhe imagem original sensível.

- [ ] Nomes dos dois integrantes e links verdadeiros (repo e site).
- [ ] Quadro com três colunas e responsáveis.
- [ ] PR revisado com comentário, ajuste e merge; commits de ambos.
- [ ] Docker e agente online; explicar portas e volumes.
- [ ] Jenkinsfile com etapas reais e branch main.
- [ ] SonarQube Quality Gate e política de bloqueio.
- [ ] Terraform validate/plan, aprovação, state persistente.
- [ ] Site publicado com duas páginas testadas.
- [ ] Build inicial positivo, build de falha com log, build após correção.
- [ ] Ausência de deploy na falha.
- [ ] Registro reflexivo de até UMA página, preenchido com fatos reais.

Anexe o documento de evidências e relatório de até uma página no Teams. O enunciado não obriga formato único: sugerimos PDF final exportado, com prints e relatório separado; não enviem o ZIP base como substituto do repositório. Não removam o site antes da avaliação.

## 12. Erros comuns

| Sintoma | Correção |
|---|---|
| Waiting for next available executor | Confira agente online, label p4-linux e executor |
| npm ci falha por lock ausente | npm install local, commit package-lock.json |
| Sonar project key ausente | Confira sonar-project.properties e raiz |
| Sonar unreachable | Use http://p4-sonar:9000 dentro da rede p4-net, não localhost |
| Gate falhou | Abra painel, resolva problemas reais, execute novamente |
| terraform fmt -check falha | terraform fmt na pasta infra, commit |
| Terraform 401/403 | IDs de credentials, conta correta, Pages Edit |
| Nome já existe | Confira state; importe corretamente ou escolha nome único antes do primeiro apply |
| State perdido | Pare; recupere backup privado, não recrie recurso às cegas |
| Wrangler 404/401 | Nome idêntico ao Terraform, credencial e conta |
| Site sem página inicial | site/index.html presente; confira URL de produção e branch main |
| HTMLHint não detectou erro | Confirme .htmlhintrc, npm test e regra tagname-lowercase |

## 13. Apresentação (8–10 minutos)

0:00–1:00 Integrante 1: problema, solução, site e quadro.
1:00–2:30 Integrante 1: branch, commits, PR e revisão real.
2:30–4:30 Integrante 2: Docker (controlador/agente/Sonar), pipeline, HTMLHint e Quality Gate.
4:30–6:00 Integrante 2: Terraform, plano, aprovação, state, Wrangler.
6:00–8:00 Ambos: mostrar três builds, erro, log, bloqueio, commit de correção, site final e navegação.
8:00–9:30 Ambos: dificuldade real e resposta final.

Fluxo contínuo: integração das alterações via Git e processo repetível no Jenkins. Feedback frequente: revisão do colega, HTMLHint, Sonar, plano e testes de navegação. Aprendizado: identificar erro pelo log, corrigir com commit e confirmar que a entrega foi segura. CI é integração e verificações; CD aqui é entrega/publicação com aprovação humana de infraestrutura.

## 14. Referências

- Projeto P4 Devops - final (2).pdf, itens 1–6 e critérios de avaliação.
- Devops – aula 2, organização Kanban; aula 3, Git; aula 4, Pull Request; aula 5, HTMLHint e CI/CD; aula 6, Docker; aula 7, Jenkins.
- Guia_Pipeline_Jenkins_GitHub.pdf, seções 2–8 (SCM e Jenkinsfile).
- Aula 8 SonarQube_Jenkins alunos.pdf; Projeto P3 Sonarqube.pdf; Sonar x Jenkins devops documentação (1).pdf (credenciais, configuração e diagnóstico); Integração Jenkins e SonarQube – Projeto MedScan.
- Aula 9 – Terraform.pdf, slides 12–24 e 27.
- Cloudflare: https://developers.cloudflare.com/pages/how-to/use-direct-upload-with-continuous-integration/
- SonarQube: https://docs.sonarsource.com/sonarqube-server/2025.2/analyzing-source-code/ci-integration/overview

Nota: os exemplos de terminal e arquivos foram elaborados para o cenário proposto; não foram executados contra uma conta GitHub, Jenkins ou Cloudflare real. Ajustem nomes/versões de acordo com o ambiente existente. A variante de agente WebSocket e state em volume é uma adaptação da infraestrutura das aulas.
