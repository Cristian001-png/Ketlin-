#!/usr/bin/env bash
# PreToolUse (Bash): bloqueia git push e leitura de .env para todos;
# o operador só roda scripts de ultron/fluxos/aprovados/.
# Saída 0 libera, saída 2 bloqueia (a mensagem no stderr volta para o agente).
set -u

entrada=$(cat)

if ! agente=$(jq -r '.agent_type // ""' <<<"$entrada" 2>/dev/null) ||
   ! cmd=$(jq -r '.tool_input.command // ""' <<<"$entrada" 2>/dev/null); then
  echo "guarda-bash: entrada inválida, comando bloqueado." >&2
  exit 2
fi

# git push, em qualquer forma (git -C x push, git push, etc.).
if grep -Eq '(^|[^[:alnum:]_-])git([[:space:]]+-[^[:space:]]+([[:space:]]+[^-[:space:]][^[:space:]]*)?)*[[:space:]]+push([^[:alnum:]_-]|$)' <<<"$cmd"; then
  echo "guarda-bash: git push só com uma pessoa, fora dos agentes." >&2
  exit 2
fi

# Arquivos .env (.env, .env.local, x/.env...).
if grep -Eq '(^|[^[:alnum:]_])\.env([^[:alnum:]_]|$)' <<<"$cmd"; then
  echo "guarda-bash: acesso a arquivos .env bloqueado." >&2
  exit 2
fi

# Construtor: barreira simples contra mexer em .claude/ e ultron/ pelo terminal.
if [ "$agente" = construtor ] && grep -Eq '(^|[^[:alnum:]_.-])(\./)?(\.claude|ultron)(/|[[:space:]]|$)' <<<"$cmd"; then
  echo "guarda-bash: o construtor não mexe em .claude/ nem em ultron/." >&2
  exit 2
fi

if [ "$agente" = operador ]; then
  raiz=${CLAUDE_PROJECT_DIR:-$PWD}
  # Exatamente: [bash|sh] [./ ou raiz/]ultron/fluxos/aprovados/<nome>.sh, sem argumentos
  if grep -Eq '[;&|`$<>(){}\\]|\.\.' <<<"$cmd"; then
    echo "guarda-bash: o operador não pode encadear, redirecionar ou subir pastas." >&2
    exit 2
  fi
  read -r -a partes <<<"$cmd"
  i=0
  case "${partes[0]:-}" in bash|sh) i=1 ;; esac
  script=${partes[$i]:-}
  script=${script#./}
  script=${script#"$raiz"/}
  if [ "${#partes[@]}" -gt $((i + 1)) ]; then
    echo "guarda-bash: o operador roda o fluxo sem argumentos." >&2
    exit 2
  fi
  if [[ "$script" =~ ^ultron/fluxos/aprovados/[[:alnum:]_.-]+\.sh$ ]]; then
    exit 0
  fi
  echo "guarda-bash: o operador só roda scripts de ultron/fluxos/aprovados/." >&2
  exit 2
fi

exit 0
