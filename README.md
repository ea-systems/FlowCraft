# FlowCraft

Sem `--project-path`, o instalador usa o escopo global: `.agents/skills/flowcraft/` para o Codex e `%USERPROFILE%/.claude/skills/flowcraft/` mais `%USERPROFILE%/.claude/commands/flowcraft/` para o Claude Code. Para instalar somente no projeto, informe `--project-path <pasta>`; `--global` explicita o comportamento global.

FlowCraft é o nome público do pacote `flowcraft`: um fluxo de negócio, arquitetura, prototipação, coordenação e execução assistida por IA.

## Instalação via npx

Do repositório GitHub:

```powershell
npx github:ea-systems/FlowCraft install --target both
```

Após a publicação no npm:

```powershell
npx @ea-systems/flowcraft install --target both
```

Para atualizar uma instalação existente:

```powershell
npx @ea-systems/flowcraft update --target both
```

Use `--what-if` para simular a atualização sem alterar arquivos.

Para remover os adaptadores instalados:

```powershell
npx @ea-systems/flowcraft uninstall --target both --yes
```

Antes de remover, use `--what-if`. No escopo global, o comando remove somente `.agents/skills/flowcraft`, `.claude/skills/flowcraft` e `.claude/commands/flowcraft`.

O identificador interno `flowcraft` é preservado para compatibilidade com instalações existentes.

O pacote `@ea-systems/flowcraft` (`0.3.0`) leva o FlowCraft v5.4 ao Codex e ao Claude Code. Use-o para especificar produto, projetar, prototipar, coordenar e executar software assistido por IA.

## Estrutura

- [`core/`](core/) reúne as referências normativas dos cinco papéis e o [manual operacional](core/manual-operacional.md).
- [`codex/`](codex/) contém o [manifesto do Codex](codex/.codex-plugin/plugin.json) e a [skill `flowcraft`](codex/skills/flowcraft/SKILL.md), com roteamento e referências locais.
- [`claude/`](claude/) contém o [manifesto do Claude Code](claude/.claude-plugin/plugin.json), a [skill `flowcraft`](claude/skills/flowcraft/SKILL.md) e os [cinco comandos](claude/commands/), com referências locais na pasta da skill.

A v1 usa as ferramentas nativas de cada plataforma e funciona sem servidores ou configuração de MCP.

## Instalação local

### Instalador PowerShell

Na raiz do pacote, execute o instalador apontando para o projeto de destino. Ele não sobrescreve uma instalação existente sem `-Force`.

```powershell
.\scripts\install.ps1 -Target Both -ProjectPath "C:\caminho\do\projeto"
```

Use `-Target Codex` ou `-Target Claude` para instalar apenas um adaptador. Para conferir as ações sem alterar arquivos, acrescente `-WhatIf`; para atualizar uma instalação existente, acrescente `-Force`.

O adaptador Codex é instalado em `.agents/skills/flowcraft/`. O adaptador Claude Code é instalado em `.claude/plugins/flowcraft/`, e o instalador mostra o comando `claude --plugin-dir` correspondente. Os diretórios internos permanecem assim para compatibilidade.

### Codex

Copie a pasta inteira `flowcraft-plugin/codex/skills/flowcraft/`, incluindo `references/`, para `.agents/skills/` na raiz do projeto em que vai trabalhar. O caminho final deve ser `.agents/skills/flowcraft/SKILL.md`. Para disponibilizar a skill em todos os seus projetos, use `~/.agents/skills/` como destino.

Abra o Codex no projeto de destino e selecione `$flowcraft` ao escrever o pedido. Se a skill não aparecer, confira o caminho e reinicie o Codex. [Documentação de skills do Codex](https://learn.chatgpt.com/docs/build-skills)

### Claude Code

No terminal, a partir da raiz do projeto em que vai trabalhar, carregue o adaptador local na sessão. Use o caminho absoluto para a pasta `claude/` do pacote. No PowerShell, para este checkout, execute o comando abaixo.

```powershell
claude --plugin-dir "F:\Projetos\Prompt\flowcraft-plugin\claude"
```

Na sessão, digite `/flowcraft:` para localizar os comandos. Repita `--plugin-dir` ao iniciar outra sessão que precise do plugin. [Documentação de plugins do Claude Code](https://code.claude.com/docs/en/plugins/install)

## Acionar os cinco modos

| Modo | Quando usar | Pedido no Codex | Comando no Claude Code |
| --- | --- | --- | --- |
| `produto` | Definir e aprovar negócio antes da camada técnica. | `$flowcraft especificar o produto deste projeto` | `/flowcraft:produto Briefing do produto` |
| `projetar` | Estudar um projeto novo e, após aprovação, detalhar a especificação e o protótipo. | `$flowcraft projetar um projeto novo para gerenciar reservas de salas` | `/flowcraft:projetar Sistema de reservas de salas` |
| `ajustar` | Auditar o projeto existente e especificar a mudança com critérios de não regressão. | `$flowcraft ajustar o projeto existente para permitir cancelamento de reservas` | `/flowcraft:ajustar Permitir cancelamento de reservas` |
| `prototipar` | Transformar a especificação em protótipos visuais e preparar o aceite. | `$flowcraft prototipar as telas aprovadas` | `/flowcraft:prototipar` |
| `coordenar` | Conferir dependências, gerenciar a fila liberada e consolidar as validações. | `$flowcraft coordenar a fila de lotes liberados` | `/flowcraft:coordenar` |
| `executar` | Implementar e validar o lote liberado de acordo com seu contrato. | `$flowcraft executar o lote LOTE-03` | `/flowcraft:executar LOTE-03` |

Para coordenar um único lote, use `$flowcraft coordenar somente o LOTE-03` ou `/flowcraft:coordenar LOTE-03`. Ao indicar um ID `LOTE-XX`, você limita a execução a esse lote, também em coordenação. O agente encerra ao concluir o lote ou registrá-lo como parcial ou bloqueado. Para iniciar outro lote, dê uma nova instrução explícita. Ao autorizar a fila, o Coordenador pode selecionar o próximo lote `LIVRE` e delegar um lote por vez.

## Portões de aprovação

- **Projeto novo.** Aprove a proposta de produto, escopo, stack e infraestrutura antes da fase técnica. O fluxo permite começar pela fase técnica quando você já forneceu essas definições e pede expressamente para pular o estudo. [Projetista Novo](core/projetista-novo.md)
- **Ajuste.** Confirme a proposta antes do detalhamento dos lotes quando houver mudança de escopo, infraestrutura ou custo. [Projetista Ajuste](core/projetista-ajuste.md)
- **Prontidão e aceite visual.** Confirme as aprovações aplicáveis da documentação e dos wireframes. A implementação da interface depende do aceite visual, que pode ser humano ou delegado ao Prototipador ou ao Projetista quando a tela não tem risco de dados nem jurídico. Lotes independentes de backend podem ser liberados enquanto a UI aguarda aprovação.
- **Execução.** Antes de editar, confira o estado real do projeto, o contrato, as dependências e a aprovação do lote com status `LIVRE`. Registre divergências de negócio, segurança ou UI para decisão humana. Preserve o trabalho preexistente, revise o diff e siga as permissões do ambiente, as travas de Git e as aprovações específicas para ações sensíveis. [Executor](core/executor.md)

## Como o Coordenador gerencia a execução

- **Subagentes.** Quando a sessão permite e você autoriza, o Coordenador delega um lote por vez ao Executor e aciona auditoria proporcional ao risco. Risco crítico exige auditoria independente. Se ela estiver indisponível no modo de agente único, o mesmo agente faz a auto-revisão crítica do diff em uma etapa separada e registra a indisponibilidade da auditoria.
- **Modelos.** O Coordenador usa o menor nível de capacidade compatível com a complexidade e o risco, do econômico ao equilibrado e ao avançado. Codex, Claude e Gemini são provedores elegíveis quando confirmados pela ferramenta; Gemini não altera a matriz e não atende sozinho a lotes críticos sem capacidade máxima e auditoria independente. Se a troca de modelo estiver indisponível ou sem confirmação, registra a recomendação e o modelo efetivo quando conhecido.
- **Pendências.** Ao encontrar uma definição pendente, o Coordenador designa um dono e aciona o papel certo: o PO para regra de negócio, permissão, escopo e aceite; o Projetista Técnico para arquitetura, dados e infraestrutura; e o Prototipador para tela, UX e aceite visual. Decisões de Classe C continuam com o humano. Ver *Dono de definição pendente* em [`core/coordenador.md`](core/coordenador.md).
- **Tokens e contexto.** O Coordenador lê apenas os trechos pertinentes e envia ao Executor o ID, objetivo, critérios de aceite, referências aplicáveis, arquivos-alvo e restrições. O auditor recebe objetivo, critérios, diff e resultados dos testes. Perto do limite de contexto, o Coordenador estabiliza o trabalho, registra o ponto de retomada e encerra a sessão. [Referência do Coordenador](core/coordenador.md)

## Licença

A licença do pacote ainda não está definida. A definição depende de decisão do proprietário com avaliação jurídica.
