#!/usr/bin/env bash
# Confere se esta cópia da skill é a mais atual do repositório. Só avisa:
# nunca instala, nunca dá pull e nunca escreve na pasta da skill.
#
# Não depende da ferramenta (Claude Code, Cursor ou outra). O que muda entre
# elas é como a skill chegou à máquina, e é isso que o script detecta:
#   - clone git do repositório: compara o commit;
#   - só a pasta copiada, ou o cache de plugin: compara o conteúdo da pasta
#     com cada commit publicado. O número da versão sozinho não basta, porque
#     já entrou correção sem mudar o número.
#
# Uso:
#   bash check-version.sh          mostra sempre o resultado
#   bash check-version.sh --hook   para início de sessão: só fala se houver
#                                  versão nova, sai sempre com 0 e, estando em
#                                  dia, consulta no máximo a cada 10 minutos
#
# Saída: 0 em dia, 10 há versão mais nova, 2 não deu para conferir.
set -u

REPO_URL="${SKILL_REPO_URL:-https://github.com/dweniel/faststore-io-webchat-skill.git}"
SKILL_PATH="skills/faststore-v4-copilot"
THROTTLE_SECONDS=600

HOOK=0
[ "${1:-}" = "--hook" ] && HOOK=1

SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
ROOT="$(cd "$SKILL_DIR/../.." && pwd -P)"
MARKER="${XDG_CACHE_HOME:-$HOME/.cache}/faststore-v4-copilot/last-check"
TMP=""
trap '[ -z "$TMP" ] || rm -rf "$TMP"' EXIT

# Sem pedir senha e sem ficar preso numa rede parada.
export GIT_TERMINAL_PROMPT=0
export GIT_SSH_COMMAND="${GIT_SSH_COMMAND:-ssh -o BatchMode=yes -o ConnectTimeout=10}"
remote_git() {
  git -c credential.interactive=false -c http.lowSpeedLimit=1 -c http.lowSpeedTime=10 "$@" 2>/dev/null
}

read_version() { sed -n 's/.*"version"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p'; }

# finish <código> <mensagem>
finish() {
  if [ "$HOOK" -eq 1 ]; then
    if [ "$1" -eq 10 ]; then
      echo "$2"
    elif [ "$1" -eq 0 ]; then
      mkdir -p "$(dirname "$MARKER")" 2>/dev/null && date +%s > "$MARKER" 2>/dev/null
    fi
    exit 0
  fi
  echo "$2"
  exit "$1"
}

how_to_update() {
  case "$SKILL_DIR" in
    */.claude/plugins/*)
      echo "claude plugin marketplace update dweniel-skills && claude plugin update faststore-v4-copilot@dweniel-skills" ;;
    *)
      if [ "$IS_CLONE" -eq 1 ]; then
        echo "git -C \"$ROOT\" pull --ff-only"
      else
        echo "copiar de novo a pasta $SKILL_PATH do repositório para $SKILL_DIR"
      fi ;;
  esac
}

outdated() {
  finish 10 "Há versão mais nova da skill faststore-v4-copilot.
Instalada: $1
Disponível: $REMOTE_LABEL
Nada foi instalado. Avise o usuário e pergunte se ele quer atualizar antes de seguir.
Se ele aceitar: $(how_to_update)"
}

if [ "$HOOK" -eq 1 ] && [ -f "$MARKER" ]; then
  last="$(cat "$MARKER" 2>/dev/null)"
  case "$last" in ''|*[!0-9]*) last=0 ;; esac
  [ $(( $(date +%s) - last )) -lt "$THROTTLE_SECONDS" ] && exit 0
fi

# Só vale como versão desta skill se o plugin.json for mesmo o dela: na cópia
# simples, dois níveis acima pode ser qualquer pasta.
LOCAL_VERSION=""
if grep -q '"name"[[:space:]]*:[[:space:]]*"faststore-v4-copilot"' "$ROOT/.claude-plugin/plugin.json" 2>/dev/null; then
  LOCAL_VERSION="$(read_version < "$ROOT/.claude-plugin/plugin.json")"
fi
command -v git >/dev/null 2>&1 ||
  finish 2 "Não deu para conferir a versão da skill: git não encontrado. Instalada: $LOCAL_LABEL."

# Um clone só conta se a raiz dele for a desta skill, e não a de um projeto ou
# de dotfiles que por acaso contém a cópia.
IS_CLONE=0
LOCAL_SHA=""
if [ -n "$LOCAL_VERSION" ] && [ -e "$ROOT/.git" ]; then
  LOCAL_SHA="$(git -C "$ROOT" rev-parse --verify HEAD 2>/dev/null)" && IS_CLONE=1
fi
# A pasta copiada não tem plugin.json: o número vem do cabeçalho do SKILL.md.
if [ -z "$LOCAL_VERSION" ]; then
  LOCAL_VERSION="$(sed -n 's/^  version:[[:space:]]*"\([^"]*\)".*/\1/p' "$SKILL_DIR/SKILL.md" 2>/dev/null | sed -n 1p)"
fi
LOCAL_LABEL="${LOCAL_VERSION:-versão não identificada}"
[ "$IS_CLONE" -eq 1 ] && LOCAL_LABEL="$LOCAL_VERSION (commit ${LOCAL_SHA:0:7})"

REMOTE_SHA="$(remote_git ls-remote "$REPO_URL" HEAD | awk '$2 == "HEAD" { print $1 }')"
[ -n "$REMOTE_SHA" ] ||
  finish 2 "Não deu para conferir a versão da skill: o repositório não respondeu (sem rede ou sem acesso). Instalada: $LOCAL_LABEL. Não afirme que é a mais atual."

if [ "$IS_CLONE" -eq 1 ]; then
  note=""
  [ -z "$(git -C "$ROOT" status --porcelain 2>/dev/null)" ] || note=" Há alterações locais sem commit."
  if [ "$LOCAL_SHA" = "$REMOTE_SHA" ]; then
    finish 0 "Skill em dia: $LOCAL_LABEL.$note"
  fi
  if git -C "$ROOT" merge-base --is-ancestor "$REMOTE_SHA" HEAD 2>/dev/null; then
    finish 0 "Skill em dia: $LOCAL_LABEL, com commits locais ainda não publicados.$note"
  fi
fi

# Daqui em diante é preciso o histórico. Vai para uma pasta temporária,
# apagada na saída.
TMP="$(mktemp -d "${TMPDIR:-/tmp}/skill-version.XXXXXX")" ||
  finish 2 "Não deu para conferir a versão da skill: sem pasta temporária. Instalada: $LOCAL_LABEL."
REPO="$TMP/repo.git"
remote_git clone --quiet --bare "$REPO_URL" "$REPO" ||
  finish 2 "Não deu para conferir a versão da skill: falha ao ler o repositório. Instalada: $LOCAL_LABEL. Não afirme que é a mais atual."

version_at() { git --git-dir="$REPO" show "$1:.claude-plugin/plugin.json" 2>/dev/null | read_version; }
label_at() {
  echo "$(version_at "$1") (commit ${1:0:7}, $(git --git-dir="$REPO" show -s --format=%cd --date=short "$1"))"
}
REMOTE_SHA="$(git --git-dir="$REPO" rev-parse HEAD)"
REMOTE_LABEL="$(label_at "$REMOTE_SHA")"

[ "$IS_CLONE" -eq 1 ] && outdated "$LOCAL_LABEL"

# Identidade do conteúdo da pasta, calculada num índice temporário. O índice
# começa no HEAD para que a permissão de execução perdida na cópia não conte.
printf '.DS_Store\n' > "$TMP/ignore"
mkdir -p "$TMP/tree/$SKILL_PATH"
cp -R "$SKILL_DIR/." "$TMP/tree/$SKILL_PATH/"
local_git() {
  GIT_INDEX_FILE="$TMP/index" git --git-dir="$REPO" --work-tree="$TMP/tree" \
    -c core.bare=false -c core.fileMode=false -c core.autocrlf=false -c core.excludesFile="$TMP/ignore" "$@" 2>/dev/null
}
LOCAL_TREE="$(cd "$TMP/tree" && local_git read-tree HEAD && local_git add -A -- "$SKILL_PATH" &&
  git --git-dir="$REPO" rev-parse --verify "$(local_git write-tree):$SKILL_PATH" 2>/dev/null)"
[ -n "$LOCAL_TREE" ] ||
  finish 2 "Não deu para conferir a versão da skill: falha ao comparar os arquivos. Instalada: $LOCAL_LABEL. Disponível: $REMOTE_LABEL."

if [ "$LOCAL_TREE" = "$(git --git-dir="$REPO" rev-parse "HEAD:$SKILL_PATH")" ]; then
  finish 0 "Skill em dia: mesmo conteúdo da $REMOTE_LABEL."
fi
for commit in $(git --git-dir="$REPO" rev-list HEAD); do
  if [ "$LOCAL_TREE" = "$(git --git-dir="$REPO" rev-parse --verify --quiet "$commit:$SKILL_PATH")" ]; then
    outdated "$(label_at "$commit")"
  fi
done

# Conteúdo que nunca foi publicado: cópia editada. O número, se houver, ainda
# separa uma cópia velha de uma atual.
if [ -n "$LOCAL_VERSION" ] && [ "$LOCAL_VERSION" != "$(version_at HEAD)" ]; then
  oldest="$(printf '%s\n%s\n' "$LOCAL_VERSION" "$(version_at HEAD)" | sort -t. -k1,1n -k2,2n -k3,3n | sed -n 1p)"
  [ "$oldest" = "$LOCAL_VERSION" ] && outdated "$LOCAL_VERSION, com arquivos editados"
fi
finish 2 "Não deu para afirmar se a skill está em dia: os arquivos não batem com nenhuma versão publicada (cópia editada). Instalada: $LOCAL_LABEL. Disponível: $REMOTE_LABEL. Avise o usuário."
