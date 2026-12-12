# Decisões

- 2026-12-12: pastas de escrita por agente — ultron→memoria, arquiteto→planos, pesquisador→pesquisa, trader→papel, marketing→conteudo, vendas→vendas, evolutor→propostas, construtor→fluxos (fora de aprovados) — pessoa responsável — regra 4 do CLAUDE.md
- 2026-12-12: operador, critico e agentes sem pasta definida não gravam arquivos; ultron/fluxos/aprovados é só de pessoas e ultron/log só do hook diario.sh — pessoa responsável — padrão mais restrito até haver decisão
- 2026-12-12: git push e acesso a .env bloqueados por hook para todos; operador só roda scripts de ultron/fluxos/aprovados — pessoa responsável — testes dos hooks
- 2026-12-12: construtor passa a gravar código em qualquer pasta do projeto, menos .claude/, ultron/ e .env (antes: ultron/fluxos) — pessoa responsável — regras do construtor.md
- 2026-12-12: ultron/conteudo/metricas é só da pessoa; criador grava em ultron/conteudo/rascunhos — pessoa responsável — proteger as exportações e preparar o agente criador
- 2026-12-12: ultron deixa de gravar arquivos e só delega; a pasta ultron/memoria passa ao agente memoria; guardiao não grava — pessoa responsável — nova versão do ultron.md
- 2026-12-12: agente memoria grava em ultron/memoria e na sua memória própria .claude/agent-memory/memoria/ (memory: project) — pessoa responsável — frontmatter do memoria.md
- 2026-12-12: leads (ultron/vendas/leads-*.md) e rascunhos de vendas ficam fora do GitHub via .gitignore — pessoa responsável — LGPD
- 2026-12-12: settings.json nega .env, secrets, git push, rm -rf, curl, wget e sudo para todos, e desliga o modo que pula permissões — pessoa responsável — item 1 da auditoria do guardiao
- 2026-12-12: guarda-escrita e guarda-bash anotam cada bloqueio em ultron/log/agentes.log — pessoa responsável — evidência para o evolutor
- 2026-12-12: aprovação é só da pessoa humana dona do projeto; nenhum agente aprova, nem o ULTRON — pessoa responsável — ULTRON consta como responsável no CLAUDE.md
- 2026-12-12: settings.json com "agent": "ultron"; um claude simples dentro de projeto-ultron/ já abre no ULTRON — pessoa responsável — falar com o ULTRON sem digitar --agent
