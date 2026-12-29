# faststore-v4-copilot

Skill que instala o copiloto WebChat da Weni numa loja FastStore v4, ou monta
uma demonstração só da página inicial de uma loja que não é FastStore (Wake,
VTEX IO, Shopify, loja própria). As instruções que o agente segue estão em
`skills/faststore-v4-copilot/SKILL.md`; o código do painel está em
`skills/faststore-v4-copilot/vendor/webchat/` e o servidor da demo em
`skills/faststore-v4-copilot/scripts/homepage-plugin.mjs`.

## Instalar no Claude Code (plugin)

Este repositório é um marketplace de plugin. Dentro de uma sessão do Claude
Code:

```
/plugin marketplace add dweniel/faststore-io-webchat-skill
/plugin install faststore-v4-copilot@dweniel-skills
```

O repositório é privado: o `git` da máquina precisa ter acesso a ele (login do
GitHub com permissão de leitura).

Para testar uma cópia local sem instalar:

```
claude --plugin-dir /caminho/para/faststore-io-webchat-skill
```

### Atualizar

A skill avisa quando há versão nova e nunca se atualiza sozinha (ver
[Conferir a versão](#conferir-a-versão)). Para atualizar o plugin:

```
claude plugin marketplace update dweniel-skills
claude plugin update faststore-v4-copilot@dweniel-skills
```

ou, dentro de uma sessão, `/plugin` → aba Marketplaces → `dweniel-skills` →
**Update marketplace**.

## Instalar no Cursor

Copiar `skills/faststore-v4-copilot` para `~/.cursor/skills/faststore-v4-copilot`.
O Cursor aplica a skill sozinho quando o pedido combina com a descrição do
`SKILL.md`. A raiz do repositório é o plugin; não é a pasta que o Cursor lê.

## Conferir a versão

[check-version.sh](skills/faststore-v4-copilot/scripts/check-version.sh)
compara a cópia instalada com este repositório e só avisa. Funciona em
qualquer ferramenta, com clone git, plugin ou só a pasta copiada:

```
bash skills/faststore-v4-copilot/scripts/check-version.sh
```

Sai com `0` em dia, `10` se há versão mais nova e `2` se não deu para
conferir. O `SKILL.md` manda o agente rodar isso antes de usar a skill. No
Claude Code, o hook `SessionStart` ([hooks/hooks.json](hooks/hooks.json))
também confere ao abrir a sessão e só fala quando há versão nova.

Ao publicar uma versão, subir o número em `.claude-plugin/plugin.json` e em
`metadata.version` no `SKILL.md`.

## O que a máquina precisa ter

A skill monta e publica a demo com ferramentas comuns: Node 18+, `git` e, para
publicar, o login da Vercel (`npx vercel`). O trilho de loja FastStore real
também pede acesso de leitura ao repositório privado
`weni-ai/webchat-faststore`.
