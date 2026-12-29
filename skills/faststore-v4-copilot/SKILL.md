---
name: faststore-v4-copilot
description: >-
  Sobe o WebChat numa FastStore de produção, publica na Vercel uma demo
  FastStore ou VTEX IO, ou linka o painel num workspace de desenvolvimento
  de uma loja VTEX IO. Use quando o usuário pedir para onboardar, injetar ou
  replicar o webchat, copiloto, template da Ri Happy, pacote webchat-copilot
  ou weni-ai/webchat-faststore, ou quando pedir uma demo da home ou um
  vtex link do painel. Não use para customCss do WWC, para o pixel
  vtex.agentic-cx, nem para a vitrine inteligente. Não publique no master.
metadata:
  version: "1.0.13"
---

# FastStore v4 — copiloto

Trilho React fixo na borda direita. O painel abre o próprio WebSocket
(`wss://websocket.weni.ai/ws`). A loja cede o espaço com `padding-right` no
`body`. Não é o widget `#wwc` e não se faz com `customCss`.

Contratos de arquivo: [wiring.md](wiring.md). Marca da loja: [branding.md](branding.md).

**Obrigatório no caminho FastStore:** o template chega com a cara de outro cliente. Aplicar a marca
da loja ([branding.md](branding.md)) e passar no portão daquele arquivo
**antes** do primeiro `yarn dev` e antes de qualquer push. O usuário nunca deve
ver o template cru, nem localmente.

## Conferir a versão da skill

**Obrigatório, antes de usar a skill em qualquer projeto:** verificar se ela
está na versão mais atual, comparando a cópia instalada com o repositório
dela. Só leitura.

1. Rodar [scripts/check-version.sh](scripts/check-version.sh), a partir da
   pasta deste arquivo. Serve em qualquer ferramenta (Claude Code, Cursor ou
   outra) e em qualquer instalação (clone git, plugin ou pasta copiada):

   ```bash
   bash scripts/check-version.sh
   ```

2. Código de saída `0`: está em dia, seguir.
3. Código `10`: há versão mais nova. Avisar o usuário com a versão instalada e
   a disponível, e perguntar se ele quer atualizar antes de seguir. **Não
   instalar, não dar `git pull` e não atualizar sozinho.**
4. Código `2`: não deu para conferir (sem rede, sem acesso ou cópia editada).
   Dizer isso e qual versão está instalada. Não afirmar que é a mais atual.
5. Se o script não puder rodar, comparar à mão o commit ou o `version` do
   `.claude-plugin/plugin.json` (ou do cabeçalho deste arquivo) com o do repositório
   `https://github.com/dweniel/faststore-io-webchat-skill`. O número sozinho
   não basta: já entrou correção sem mudar o `version`.

## Escolher o caminho

Antes de ler código ou clonar repositório, pergunte com escolha estruturada.
Uma pergunta só, com estas quatro opções, nesta ordem. Mostre o título e a
descrição. Não escolha pelo usuário. Se ele já tiver dito nesta conversa, não
pergunte de novo.

1. **Subir o WebChat na FastStore de produção** — Instala o copiloto na loja
   que está no ar. Necessário acesso ao repositório da FastStore de produção.
   O resultado é branch, PR e preview do WebOps; o domínio de produção
   continua o mesmo.
2. **Subir uma demo do WebChat no modelo FastStore (publicado na Vercel)** —
   Monta o painel numa FastStore v4 separada e publica na Vercel. Não altera
   o repositório nem o domínio de produção.
3. **Subir uma demo do WebChat no modelo VTEX IO (publicado na Vercel)** —
   Copia só a página inicial de uma loja VTEX IO, coloca o painel por cima e
   publica na Vercel. Não entra na loja por pixel nem por `vtex link`.
4. **Subir o WebChat na loja VTEX IO, num workspace de desenvolvimento** —
   Linka o painel na conta do cliente, só nesse workspace. O `master` e o
   domínio de produção não mudam. Exige o papel VTEX IO Admin.

### Subir o WebChat na FastStore de produção

Exigir acesso de leitura ao repositório para inspecionar a implementação atual
e acesso de escrita para enviar branch e PR. Permissão no VTEX Admin não concede
permissão no GitHub.

Fluxo:

1. Clonar o repositório conectado ao WebOps.
2. Criar uma branch `feat/copilot-webchat`.
3. Instalar o copiloto.
4. Subir a loja localmente e passar na verificação do browser. Este passo é
   obrigatório. Sem `yarn dev` em `http://localhost:3000` e sem a lista de
   [Verificar no browser](#verificar-no-browser) cumprida, parar. Não existe
   atalho para o GitHub da loja.
5. Portão de envio, abaixo. Só depois dele: push da branch e abertura do PR.
6. Entregar o preview de branch gerado pelo WebOps para aprovação.
7. Merge na branch de produção é outro portão, separado. O domínio de
   produção permanece o mesmo; não há troca manual de link.

### Portão antes do GitHub de produção

O destino é o repositório oficial da FastStore de produção do cliente. A
escolha da opção de produção no início desta conversa não autoriza commit,
push, PR nem merge. "Pode seguir", "sobe" ou "fica pronto" durante a
instalação também não.

Commit local na branch `feat/copilot-webchat` pode existir para preparar o
diff. `git push`, `gh pr create` e merge ficam bloqueados até o operador
confirmar **depois** da loja rodando e da verificação no browser.

Ao chegar nesse ponto, parar e mostrar, em texto:

- org/nome e URL do remoto;
- branch `feat/copilot-webchat`;
- que o código alterado vai para o GitHub de produção da loja;
- que o domínio de produção ainda não muda neste passo (só branch e PR).

Perguntar se o operador autoriza o envio **desse** repositório. Esperar uma
resposta explícita nesta conversa, citando o envio ou o repositório. Sem essa
resposta, não executar push, PR nem merge. Não inferir o sim de uma mensagem
anterior.

O merge na branch de produção pede uma confirmação nova, também explícita,
depois que o operador tiver visto o preview do WebOps. A confirmação do push
não vale para o merge.

Sem acesso de leitura, não tente reconstruir a loja raspando o site publicado:
HTML e bundles não recuperam fielmente fontes, overrides, CMS e histórico. Peça
acesso temporário, um arquivo do repositório ou que alguém autorizado execute a
skill.

### Subir uma demo do WebChat no modelo FastStore

O destino é uma URL na Vercel, identificada como demo. Não é o domínio de
produção e não pede escrita no repositório do cliente.

Dois caminhos. A cópia do commit de produção vem primeiro. O starter que lê o
CMS público só entra quando esse repositório não está disponível e a loja no ar
é Headless CMS.

#### Cópia do commit de produção

Quando houver acesso de leitura ao repositório do WebOps, ou um arquivo/espelho
entregue no commit de produção:

1. Confirmar o SHA no Dashboard do WebOps.
2. Clonar esse SHA para um repositório controlado pelo usuário. Não é
   necessário acesso de escrita ao repositório do cliente.
3. Não trocar esse commit por um starter genérico.

Pedir: account name VTEX, channel UUID, URL ou pacote e SHA, e o repositório
de destino da cópia. A publicação é na Vercel.

A demo preserva o código, layout, CMS e catálogo daquele commit, acrescentando
apenas o copiloto.

#### Starter lendo o CMS público

Sem o repositório de produção, e com a loja no ar em Headless CMS
(`contentSource.type: "CMS"`, o mesmo tipo da conta):

1. Partir do starter FastStore v4. `api.storeId` é a conta no ar. Conteúdo e
   catálogo vêm da API pública
   (`https://{account}.myvtex.com/_v/cms/api/faststore/globalSections` e
   `home`).
2. Registrar em `src/components/index.tsx` as seções que o CMS publica, com a
   mesma chave. `CartSidebar`, `RegionModal` e `Children` ficam no core.
3. Seção cujo conteúdo não traz o dado para renderizar (vitrine de terceiro,
   anúncio, widget externo) fica de fora. Não inventar lista de produtos nem
   criativo.
4. Não rodar `cms-sync` nem `upload-schema`. As seções já existem na conta.
   Publicar schema local pede `vtex login` nessa conta e substitui o contrato
   que o time deles usa.

Isso não é o commit de produção: fontes, overrides e histórico do repositório
deles não vêm junto. Não raspar o HTML público nem usar proxy reverso. Nenhum
dos dois recupera o storefront.

#### Nos dois caminhos

Não conectar esse repositório ao WebOps do cliente, não trocar o Git Provider e
não refazer o onboarding do CMS. Não copiar `vtex.env`, cookies, app keys ou
outros segredos.

Por usar outro domínio e outra infraestrutura, login, checkout, cookies,
políticas de domínio, variáveis privadas e integrações podem divergir de
produção. Uma réplica integral do ambiente só existe no preview de branch do
WebOps original.

Validar se o canal aceita a origem da demo; uma allowlist pode impedir o socket
fora do domínio aprovado.

Identificar visualmente a URL como demo. Depois da verificação no browser,
publicar com `npx vercel` e entregar essa URL. Não encerrar só com o
localhost. Aprovação da demo não publica nada na loja: para ir a produção,
executar de novo a opção da FastStore de produção, que gera o PR e o preview
oficial do WebOps.

### Subir uma demo do WebChat no modelo VTEX IO

Seguir só [demo-nao-faststore.md](demo-nao-faststore.md). Parar aqui. Não
clonar FastStore, não usar WebOps e não usar o trilho
`weni-ai/webchat-faststore`.

A loja tem de ser VTEX IO (`__RUNTIME__`, `myvtex.com`). O destino é a URL da
Vercel, com o badge de demonstração. Aprovação dessa URL não publica nada na
conta VTEX.

### Subir o WebChat na loja VTEX IO, num workspace de desenvolvimento

Seguir só [io-link.md](io-link.md). Parar aqui. Não clonar FastStore, não
usar WebOps, não publicar na Vercel e não instalar o app no `master`.

A conta é VTEX IO. O destino é
`https://{workspace}--{conta}.myvtex.com`. O link não altera o domínio de
produção. Sem o papel VTEX IO Admin, parar e pedir esse papel; não cair na
cópia da Vercel no lugar.

## Não misturar com outro produto

| Alvo | Fazer |
|---|---|
| FastStore v4 (Next.js, `@faststore/cli`, `src/themes`, URL `.vtex.app`) | Esta skill. |
| VTEX IO sem acesso de link (`__RUNTIME__`, `myvtex.com`) | Demo da home na Vercel, opção 3, em [demo-nao-faststore.md](demo-nao-faststore.md). |
| VTEX IO com papel VTEX IO Admin | Painel no workspace de desenvolvimento, opção 4, em [io-link.md](io-link.md). Não usar o pixel `vtex.agentic-cx` nem o `master`. |
| Vitrine em tela dividida, `product_list`, carrinho | Skill `weni-vitrine-inteligente`. |
| Só restilizar o balão nativo | `customCss` do WWC, skill `weni-dev-toolkit`. Isso não vira o trilho. |

Escrita na Weni (PATCH, POST, assign) exige a confirmação de Project UUID da
`weni-dev-toolkit`. Ler `script.js` para achar o canal é permitido.

## Antes de copiar

1. No `discovery.config.js`, `contentSource.type` é `CP` ou `CMS`. `CMS` vale
   quando é o tipo que a conta no ar publica (Headless CMS). Outro tipo: pare.
2. Editar só `src/`. Nunca `.faststore/`.
3. Não criar rota em `pages/api`. Não chamar `vtexcommercestable` no resolver.
4. Anotar `api.storeId`, locale, fuso e o **channel UUID**.

O channel UUID é o campo `channelUuid` dentro de `WebChat.default.init` no
`script.js` publicado do app. O UUID no caminho S3
(`apptypes/wwc/{id}/script.js`) é o app de integração. Usar esse id no socket
devolve `forbidden` e o painel fica em "Reconectando".

O UUID do canal não é segredo: vai no bundle de propósito. Não colocar em
`process.env` sem `NEXT_PUBLIC_` — fica `undefined`.

## Montar

A base é **sempre** o repositório
[weni-ai/webchat-faststore](https://github.com/weni-ai/webchat-faststore)
(privado), na `main`:

```bash
gh repo clone weni-ai/webchat-faststore /tmp/webchat-faststore -- --depth 1
```

Não copiar de `~/Downloads/webchat-copilot`, de outra loja nem do template da
Ri Happy: estão desatualizados (resposta duplicada no stream, marca de outro
cliente, sem placeholder dinâmico). Sem acesso ao repositório, parar e pedir
acesso à org `weni-ai`. Anotar o SHA usado no PR da loja.

Melhoria validada numa loja que sirva para todas (bug, comportamento novo) volta
para o `webchat-faststore` num PR próprio, sem a marca da loja.

O repositório espelha `src/` da loja. O que se copia e o que se mescla está no
README dele e em [wiring.md](wiring.md). `src/components/index.tsx`,
`src/graphql/thirdParty/`, `src/styles/mixins.scss` e os `snippets/` são
**mesclados** com o que a loja já tem, nunca sobrescritos.

Ligar nesta ordem:

1. `Navbar` → `StoreChrome` (navbar de core + `<Copilot />`).
2. `ShoppingAssistant` → componente que retorna `null`.
3. `getSession` em `src/graphql/thirdParty/` (typedef + resolver + index).
4. Script de pré-pintura em `src/fonts/WebFonts.tsx`, sem remover a fonte da loja.
5. Tokens `--agx-*` dentro de `.theme`. Regras de `#wwc` e do `padding-right` **depois** do bloco `.theme`.

A navbar é o lugar global que existe em toda página sem `ViewportObserver`,
quando o CMS a publica. No footer o painel só aparece depois do scroll. Se o
operador tirar a Navbar das seções globais, o copiloto sai junto.

Se `globalSections` não tiver `Navbar`, montar o `<Copilot />` na seção global
que a conta publica com `skipLazyLoadingSection` (na Americanas, `Header`).
Manter `Navbar: StoreChrome` no registry para o caso de a seção voltar. Não
montar o painel duas vezes.

Dois sockets no mesmo contact id se expulsam. Sintoma: "Reconectando" a cada
poucos segundos, sem erro útil no log. Por isso a seção nativa sai e `#wwc`
fica `display: none`.

## Anexo no compositor

O `CopilotComposer` do `weni-ai/webchat-faststore` já manda foto: clipe à
esquerda, `accept="image/*"`, reencode JPEG e a frase como `caption` do mesmo
frame. Exigir o contrato abaixo ao copiar esse painel e ao reimplementar o
compositor. A próxima loja não nasce sem o botão.

O painel B2B da Electrolux validou o mesmo contrato e ampliou o seletor para
`image/*,video/*,audio/*,.pdf,.doc,.docx,.xls,.xlsx,.csv,.txt`.

- Clipe à esquerda do campo. `aria-label` no idioma da loja (`Anexar imagem ou arquivo` em pt-BR). O `input type=file` fica com `display: none`, tem `multiple` e o botão abre o seletor. Controle que não abre nada não entra.
- O seletor aceita vários arquivos de uma vez. Cada um vai no próprio frame, um depois do outro: espera o `ack` e só então manda o próximo, com pelo menos 1,2 s entre um upload e o outro. O socket grava o arquivo como `<urn>-<segundo unix>.<ext>` (`uploadToS3` em `pkg/websocket/helper.go`). Dois envios no mesmo segundo substituem o mesmo objeto e o supervisor fica com uma foto só. A frase escrita no campo vai só no primeiro. Um arquivo que falha mostra o nome dele e os outros seguem.
- Cada arquivo vai no frame do WebSocket, URI `data:` no campo `media`. Não há endpoint de upload. A frase vai como `caption` do mesmo frame do primeiro arquivo. Um frame só com o texto, e a foto em outro, faz o agente responder antes de ver a foto.
- Imagem: reencodar antes de enviar, lado máximo 1280, `canvas.toDataURL('image/jpeg', 0.82)`. Não mandar o resultado cru do `FileReader` para imagem: URI com parâmetro extra (`codecs=opus` ou `;` a mais) quebra o parse do MIME no socket (`pkg/websocket/helper.go` do weni-webchat-socket corta entre `/` e `;`).
- Frame grande não devolve erro: fecha o socket e o cliente trata como queda de rede. Limite prático ~8 MB depois do encolhimento. Acima disso, erro visível pedindo arquivo menor. Imagem ilegível: erro pedindo JPG ou PNG.

## Localizar para a loja

- `POC_CHANNEL_UUID` no `Copilot.tsx` — vem vazio do repositório base.
- Textos, sugestões, placeholder, disclaimer e `STATUS_LABEL` no idioma da loja.
- `storeTime.ts`: fuso e saudações.
- `DEFAULT_FLEET = []`, a menos que a loja tenha frota no CMS. Sem frota, os prompts não usam `{vehicle}`.
- Cabeçalho, avatar, cores e loader da espera: seguir [branding.md](branding.md). Não é opcional.
- Campo vindo do CMS: usar `||`, não `??`. O CMS manda `''`, e string vazia não é nullish.

## Encaixe na página

O painel é sempre `position: fixed`. O empurro é o `padding-right` do `body`,
não o painel entrando no fluxo.

- A partir de `80rem` (1280 px): `body` cede `28rem` (448 px). Expandido cede `45rem` (720 px) no mesmo breakpoint. Abaixo disso o painel cobre a página.
- Abaixo de `80rem`: drawer por cima. É o comportamento do template. Não tratar como bug.
- `$dock-min` em `src/styles/mixins.scss` e o `matchMedia('(min-width: 80rem)')` em `Copilot.tsx` são o mesmo número. Mudou um, mude o outro.
- `html[data-agx-copilot]` vem do `localStorage['agx-copilot']` antes do primeiro paint. Sem o script, a loja pinta larga e depois encolhe.

Foto de hero cortada na borda do painel, com o cabeçalho terminando exatamente onde o painel começa, é a coluna reflowada — não é overlay.

## Verificar no browser

Só depois do portão de [branding.md](branding.md). Se o `rg` do portão devolver
string visível, import ou asset do template, corrigir antes de subir.

Subir com Yarn (`npx --yes yarn@1.22.22` se `yarn` não estiver no PATH).
`Can't resolve './discovery.config.local'` é aviso. Avisos de `loadingLabel` /
`searchHistoryTitle` / `searchTopTitle` vêm do SearchInput do core.

Abrir sempre em `http://localhost:3000`, nunca `127.0.0.1`. O Next 16 bloqueia o
`/_next/webpack-hmr` de outra origem (`Blocked cross-origin request` no log), o
socket cai em 1006 e, após ~25 tentativas (~40 s), o cliente de dev dá
`location.reload()` — o drawer volta fechado e parece que "o chat fechou
sozinho". Não dá para setar `allowedDevOrigins` sem editar `.faststore/`.

Na home, com a janela ≥ 1280 px:

- título da loja, status Online, sugestões no idioma certo;
- cabeçalho, avatar e loader com a marca da loja;
- `document.querySelector('#wwc')` sem widget nativo visível;
- `getComputedStyle(document.body).paddingRight` igual a `448px`;
- borda direita do `header` igual à borda esquerda de `[data-agx-copilot-panel]`;
- sem loop de "Reconectando";
- o clipe abre o seletor para vários arquivos e o input não fica visível.

Abaixo de 1280 px o painel cobre a página. Confirmar os dois largos se a mudança mexeu no breakpoint.

No caminho de produção, esta verificação vem antes de qualquer push. O envio
ao GitHub oficial da loja segue o portão antes do GitHub de produção.
