#!/usr/bin/env bash
# SubagentStop: registra no diário quando um agente termina.
# Nunca bloqueia: sai sempre com 0.
set -u

entrada=$(cat)
raiz=${CLAUDE_PROJECT_DIR:-$PWD}
log="$raiz/ultron/log/agentes.log"

agente=$(jq -r '.agent_type // "principal"' <<<"$entrada" 2>/dev/null) || agente=desconhecido
evento=$(jq -r '.hook_event_name // "SubagentStop"' <<<"$entrada" 2>/dev/null) || evento=SubagentStop
sessao=$(jq -r '.session_id // "-"' <<<"$entrada" 2>/dev/null) || sessao=-

mkdir -p "$(dirname "$log")"
printf '%s | %s | %s | sessão %s\n' "$(date '+%Y-%m-%d %H:%M:%S %z')" "$agente" "$evento" "$sessao" >>"$log"
exit 0
