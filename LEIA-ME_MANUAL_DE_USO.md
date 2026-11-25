# FRAMEWORK DE DESENVOLVIMENTO ASSISTIDO POR IA — v5.4

## Objetivo

Fluxo integrado de descoberta, arquitetura, especificação, prototipação visual, aprovação, coordenação, implementação e auditoria. O pacote conserva os princípios v5.3: economia de tokens, zero invenção de regras de negócio pelo Executor, continuidade entre lotes livres e comandos locais de baixo risco sem confirmações artificiais.

## Arquivos e papéis

| Arquivo | Responsabilidade | Quando executar |
|---|---|---|
| `00_PROMPT_PRODUCT_OWNER.md` | Domínio, problema, escopo, regras de negócio, prioridades e critérios de aceite (`NEGOCIO-vN`) | Antes de qualquer projeto técnico |
| `01_PROMPT_PROJETISTA_NOVO.md` | Validação técnica, stack, arquitetura, infraestrutura, requisitos técnicos e lotes | Negócio aprovado para projeto novo |
| `02_PROMPT_PROJETISTA_AJUSTE.md` | Auditoria do existente, não-regressão, impacto técnico e lotes | Negócio aprovado para projeto existente/evolução |
| `05_PROMPT_DESIGNER_UI_UX_PROTOTIPADOR.md` | Design System, protótipos visuais renderizáveis, navegação, estados, responsividade e aceite | Após 01/02 e antes do frontend |
| `03_PROMPT_COORDENADOR_GERENTE.md` | Fila, modelos, custo, delegação, auditoria e liberação de lotes | Após documentação; pode executar backend independente enquanto UI aguarda |
| `04_PROMPT_EXECUTOR_CIRURGICO.md` | Código de produção, testes, revisão e commits atômicos | Sob coordenação ou agente único |

## Sequência de uso

**Projeto novo:** 00 (negócio → `NEGOCIO-vN` aprovado) → 01 (estudo técnico → arquitetura) → 05 (protótipos → aceite visual humano) → 03 → 04.

**Projeto existente:** 00 (delta de negócio aprovado) → 02 (auditoria → especificação do delta técnico) → 05 (somente telas afetadas → aceite visual) → 03 → 04.

**Execução paralela segura:** 03/04 podem implementar lotes de banco/backend já especificados e livres enquanto 05 prototipa UI. Nenhum lote frontend sem telas `APROVADO`.

## Contratos e fonte única de verdade

- `CLAUDE.md` ou `AGENTS.md`: regras operacionais, comandos e ponteiros.
- `docs/especificacao.md`: RF, RN, RNF, permissões, estados, validações e textos de negócio.
- `FIDELIDADE.md`: tokens, componentes e regras visuais aprovadas.
- `docs/inventario-de-telas.md`: `TEL-XX`, rotas, estados, permissões, status e links dos protótipos.
- `docs/prototipos/`: preview, capturas, fluxos, matriz de cobertura e auditoria visual.
- `docs/proposta/plano-de-entrega.md`: lotes e dependências.
- `docs/divergencias.md`: decisões sensíveis Classe C não resolvidas.
- `docs/execucao/estado-atual.md`: progresso verificável e ponto de retomada.

**Hierarquia:** decisões humanas aprovadas > especificação de regras e permissões > design aprovado > padrões existentes > proposta nova. Não confunda protótipo com código de produção.

## Como operar o Designer 05

Abra sessão com acesso ao repositório, aplique o prompt 05 e peça: “Prototipe todas as telas `TEL-XX` do escopo aprovado, detecte skills de design disponíveis, produza preview renderizável/navegável, documente os cinco estados, valide viewports e prepare aceite visual consolidado. Não altere regras de negócio.”

O agente deve preferir integração real com Figma/Penpot quando disponível; caso contrário, preview local HTML/React; depois SVG renderizável. ASCII/Mermaid são fallback documental, **não** aprovação visual.

## Portões e bloqueios

1. **Negócio/escopo:** 00 pede aprovação de `NEGOCIO-vN` antes do estudo técnico.
2. **Negócio sensível:** lacunas Classe C não são inventadas; bloqueie apenas dependências.
3. **Visual:** 05 apresenta telas e solicita aceite consolidado. Somente usuário/autorização formal marca `APROVADO`.
4. **Execução:** 03 libera frontend apenas quando todos os `TEL-XX` do lote estiverem aprovados e com artefato verificável.
5. **Segurança:** operações destrutivas/remotas/sensíveis exigem autorização específica; prompts não substituem permissões da IDE.

## Política de comandos

Automático, dentro do escopo aprovado: leitura/edição pontual de arquivos, geração de protótipos, lint/test/build, Git leitura, branch local, stage seletivo e commit atômico após conferir status. Exigem autorização: reset/clean destrutivos, force push, publicação, deploy, push não previamente autorizado, migrações destrutivas, despesas, mudanças de permissões sensíveis e descarte de trabalho de terceiros.

## Critérios de conclusão

- Cada RF/RN pertence a um lote e telas têm rastreabilidade `TEL-XX`.
- Cada tela de frontend tem protótipo aprovado, cinco estados cobertos e links verificáveis.
- O Executor não decide produto, permissões ou layout.
- Testes, capturas e integrações só são marcados concluídos quando realmente executados.
- Bloqueios não impedem lotes independentes.

## Instalação sugerida

Coloque os seis artefatos de papel em `docs/ia/prompts/` e mantenha este manual em `docs/ia/README.md` ou na raiz. Registre no `CLAUDE.md`/`AGENTS.md` apenas os caminhos e as regras de acionamento, evitando duplicar os prompts inteiros.

## Observação sobre ferramentas

O antigo Canvas do ChatGPT não deve ser tratado como ferramenta de prototipação disponível. O Designer 05 deve descobrir capacidades reais no ambiente, sem inventar uso de skills, links, screenshots ou testes.

