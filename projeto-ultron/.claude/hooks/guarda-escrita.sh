#!/usr/bin/env bash
# PreToolUse (Write|Edit|MultiEdit|NotebookEdit): cada agente grava só na pasta dele.
# Saída 0 libera, saída 2 bloqueia (a mensagem no stderr volta para o agente).
set -u

# Bloqueia: avisa o agente (stderr), anota no diário e sai com 2.
bloqueia() {
  echo "$1" >&2
  local log="${CLAUDE_PROJECT_DIR:-$PWD}/ultron/log/agentes.log"
  mkdir -p "$(dirname "$log")" 2>/dev/null
  printf '%s | %s | BLOQUEIO | %s\n' "$(date '+%Y-%m-%d %H:%M:%S %z')" "${agente:-principal}" "$1" >>"$log" 2>/dev/null
  exit 2
}

entrada=$(cat)
raiz=${CLAUDE_PROJECT_DIR:-$PWD}

if ! agente=$(jq -r '.agent_type // ""' <<<"$entrada" 2>/dev/null) ||
   ! alvo=$(jq -r '.tool_input.file_path // .tool_input.notebook_path // ""' <<<"$entrada" 2>/dev/null); then
  bloqueia "guarda-escrita: entrada inválida, escrita bloqueada.";
fi

if [ -z "$alvo" ]; then
  bloqueia "guarda-escrita: caminho do arquivo ausente, escrita bloqueada.";
fi

# Caminho absoluto e normalizado (resolve .. e links), relativo à raiz do projeto.
case "$alvo" in /*) ;; *) alvo="$raiz/$alvo" ;; esac
alvo=$(realpath -m -- "$alvo")
raiz=$(realpath -m -- "$raiz")
case "$alvo" in
  "$raiz"/*) rel=${alvo#"$raiz"/} ;;
  *) bloqueia "guarda-escrita: $alvo fica fora do projeto."; ;;
esac

# Pastas que nenhum agente grava: só pessoas (aprovados, metricas) ou o hook (log).
case "$rel" in
  ultron/conteudo/metricas/*)
    [ -n "$agente" ] && { bloqueia "guarda-escrita: só uma pessoa grava em ultron/conteudo/metricas/."; } ;;
  ultron/fluxos/aprovados/*)
    [ -n "$agente" ] && { bloqueia "guarda-escrita: só uma pessoa grava em ultron/fluxos/aprovados/."; } ;;
  ultron/log/*)
    [ -n "$agente" ] && { bloqueia "guarda-escrita: ultron/log/ é escrito só pelo hook diario.sh."; } ;;
esac

# Sem agent_type: é a pessoa trabalhando direto na sessão principal.
[ -z "$agente" ] && exit 0

# Construtor: grava código em qualquer lugar do projeto, menos .claude/, ultron/ e .env.
if [ "$agente" = construtor ]; then
  case "$rel" in
    .claude|.claude/*|ultron|ultron/*)
      bloqueia "guarda-escrita: o construtor não mexe em .claude/ nem em ultron/ (tentou $rel)."; ;;
  esac
  case "${rel##*/}" in
    .env|.env.*) bloqueia "guarda-escrita: o construtor não cria nem edita .env."; ;;
  esac
  exit 0
fi

case "$agente" in
  memoria)     pasta=ultron/memoria ;;
  arquiteto)   pasta=ultron/planos ;;
  pesquisador) pasta=ultron/pesquisa ;;
  trader)      pasta=ultron/papel ;;
  marketing)   pasta=ultron/conteudo ;;
  criador)     pasta=ultron/conteudo/rascunhos ;;
  vendas)      pasta=ultron/vendas ;;
  evolutor)    pasta=ultron/propostas ;;
  *)           pasta="" ;;
esac

# Memória própria do agente (frontmatter memory: project): .claude/agent-memory/<agente>/
case "$rel" in
  .claude/agent-memory/"$agente"/*) [ "$agente" = memoria ] && exit 0 ;;
esac

if [ -z "$pasta" ]; then
  bloqueia "guarda-escrita: o agente '$agente' não tem pasta de escrita; devolva o resultado ao ULTRON.";
fi

case "$rel" in
  "$pasta"/*) exit 0 ;;
esac

bloqueia "guarda-escrita: o agente '$agente' só grava em $pasta/ (tentou $rel).";
