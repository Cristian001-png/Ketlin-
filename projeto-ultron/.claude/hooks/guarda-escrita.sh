# Roda com bash, chamado pelo hook do settings.json.
# Trava do ULTRON: cada agente escreve só na pasta dele. Na sessão sem agente, quem aprova é você.
entrada=$(cat)
agente=$(printf '%s' "$entrada" | grep -o '"agent_type" *: *"[^"]*"' | head -1 | sed 's/.*"\([^"]*\)"$/\1/')
caminho=$(printf '%s' "$entrada" | grep -o '"file_path" *: *"[^"]*"' | head -1 | sed 's/.*"\([^"]*\)"$/\1/')
barrar() { echo "Bloqueado pela trava do ULTRON: $1" >&2; exit 2; }

[ -z "$agente" ] && exit 0
[ -z "$caminho" ] && barrar "não deu pra ler o caminho do arquivo."
case "$caminho" in *..*) barrar "caminho com .. não passa." ;; esac
rel="${caminho#"$CLAUDE_PROJECT_DIR"/}"
case "$rel" in /*) barrar "$agente tentou escrever fora da pasta do projeto." ;; esac
case "$rel" in ultron/fluxos/aprovados/*) barrar "só você mexe em ultron/fluxos/aprovados/." ;; esac

case "$agente" in
  arquiteto) pastas="ultron/planos/" ;;
  pesquisador) pastas="ultron/pesquisa/" ;;
  trader) pastas="ultron/papel/" ;;
  criador|marketing) pastas="ultron/conteudo/" ;;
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
