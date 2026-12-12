#!/usr/bin/env bash
# PreToolUse (Write|Edit|MultiEdit|NotebookEdit): cada agente grava só na pasta dele.
# Saída 0 libera, saída 2 bloqueia (a mensagem no stderr volta para o agente).
set -u

entrada=$(cat)
raiz=${CLAUDE_PROJECT_DIR:-$PWD}

if ! agente=$(jq -r '.agent_type // ""' <<<"$entrada" 2>/dev/null) ||
   ! alvo=$(jq -r '.tool_input.file_path // .tool_input.notebook_path // ""' <<<"$entrada" 2>/dev/null); then
  echo "guarda-escrita: entrada inválida, escrita bloqueada." >&2
  exit 2
fi

if [ -z "$alvo" ]; then
  echo "guarda-escrita: caminho do arquivo ausente, escrita bloqueada." >&2
  exit 2
fi

# Caminho absoluto e normalizado (resolve .. e links), relativo à raiz do projeto.
case "$alvo" in /*) ;; *) alvo="$raiz/$alvo" ;; esac
alvo=$(realpath -m -- "$alvo")
raiz=$(realpath -m -- "$raiz")
case "$alvo" in
  "$raiz"/*) rel=${alvo#"$raiz"/} ;;
  *) echo "guarda-escrita: $alvo fica fora do projeto." >&2; exit 2 ;;
esac

# Pastas que nenhum agente grava: só pessoas (aprovados, metricas) ou o hook (log).
case "$rel" in
  ultron/conteudo/metricas/*)
    [ -n "$agente" ] && { echo "guarda-escrita: só uma pessoa grava em ultron/conteudo/metricas/." >&2; exit 2; } ;;
  ultron/fluxos/aprovados/*)
    [ -n "$agente" ] && { echo "guarda-escrita: só uma pessoa grava em ultron/fluxos/aprovados/." >&2; exit 2; } ;;
  ultron/log/*)
    [ -n "$agente" ] && { echo "guarda-escrita: ultron/log/ é escrito só pelo hook diario.sh." >&2; exit 2; } ;;
esac

# Sem agent_type: é a pessoa trabalhando direto na sessão principal.
[ -z "$agente" ] && exit 0

# Construtor: grava código em qualquer lugar do projeto, menos .claude/, ultron/ e .env.
if [ "$agente" = construtor ]; then
  case "$rel" in
    .claude|.claude/*|ultron|ultron/*)
      echo "guarda-escrita: o construtor não mexe em .claude/ nem em ultron/ (tentou $rel)." >&2; exit 2 ;;
  esac
  case "${rel##*/}" in
    .env|.env.*) echo "guarda-escrita: o construtor não cria nem edita .env." >&2; exit 2 ;;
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
  echo "guarda-escrita: o agente '$agente' não tem pasta de escrita; devolva o resultado ao ULTRON." >&2
  exit 2
fi

case "$rel" in
  "$pasta"/*) exit 0 ;;
esac

echo "guarda-escrita: o agente '$agente' só grava em $pasta/ (tentou $rel)." >&2
exit 2
