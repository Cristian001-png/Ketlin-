# Roda com bash, chamado pelo hook do settings.json.
# Trava do ULTRON: cada agente escreve só na pasta dele. Na sessão sem agente, quem aprova é você.
entrada=$(cat)
diario="${CLAUDE_PROJECT_DIR:-$PWD}/ultron/log/agentes.log"
barrar() {
  echo "Bloqueado pela trava do ULTRON: $1" >&2
  mkdir -p "$(dirname "$diario")" 2>/dev/null
  printf '%s | %s | BLOQUEIO | guarda-escrita: %s\n' "$(date '+%Y-%m-%d %H:%M:%S %z')" "${agente:-principal}" "$1" >>"$diario" 2>/dev/null
  exit 2
}

printf '%s' "$entrada" | jq -e 'type == "object"' >/dev/null 2>&1 || barrar "entrada ilegível."
agente=$(printf '%s' "$entrada" | grep -o '"agent_type" *: *"[^"]*"' | head -1 | sed 's/.*"\([^"]*\)"$/\1/')
caminho=$(printf '%s' "$entrada" | grep -oE '"(file_path|notebook_path)" *: *"[^"]*"' | head -1 | sed 's/.*"\([^"]*\)"$/\1/')

[ -z "$agente" ] && exit 0
[ -z "$caminho" ] && barrar "não deu pra ler o caminho do arquivo."
case "$caminho" in *..*) barrar "caminho com .. não passa." ;; esac
rel="${caminho#"$CLAUDE_PROJECT_DIR"/}"
case "$rel" in /*) barrar "$agente tentou escrever fora da pasta do projeto." ;; esac
case "$rel" in ultron/fluxos/aprovados/*) barrar "só você mexe em ultron/fluxos/aprovados/." ;; esac
case "$rel" in ultron/conteudo/metricas/*) barrar "só você mexe em ultron/conteudo/metricas/." ;; esac

case "$agente" in
  arquiteto) pastas="ultron/planos/" ;;
  pesquisador) pastas="ultron/pesquisa/" ;;
  trader) pastas="ultron/papel/" ;;
  marketing) pastas="ultron/conteudo/" ;;
  criador) pastas="ultron/conteudo/rascunhos/" ;;
  vendas) pastas="ultron/vendas/" ;;
  memoria) pastas="ultron/memoria/ .claude/agent-memory/memoria/" ;;
  evolutor) pastas="ultron/propostas/" ;;
  construtor)
    case "$rel" in .claude/*|ultron/*|.env*|*/.env*) barrar "o construtor não mexe em .claude, .env nem ultron/." ;; esac
    exit 0 ;;
  *) barrar "o agente $agente não escreve arquivo." ;;
esac
for p in $pastas; do
  case "$rel" in "$p"*) exit 0 ;; esac
done
barrar "$agente só escreve em $pastas"
