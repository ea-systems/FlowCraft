# Desenho: PO, Projetista Técnico e suporte a Gemini

## Intenção

Separar a definição de negócio da definição técnica no Framework de Projeto, mantendo a matriz existente de complexidade/risco, a economia de tokens, os portões humanos e o comportamento das superfícies Codex e Claude.

O novo fluxo terá cinco papéis explícitos:

1. **PO**: dono do problema, objetivo, escopo, regras de negócio, prioridades e critérios de aceite.
2. **Projetista Técnico/Arquiteto**: transforma a especificação aprovada em arquitetura, dados, integrações, tecnologia, infraestrutura e lotes técnicos.
3. **Prototipador**: transforma requisitos e fluxos aprovados em protótipos e contrato visual.
4. **Coordenador**: organiza a fila, dependências, modelos, tokens, delegações e dúvidas.
5. **Executor**: implementa somente lotes liberados.

O PO poderá revisar a especificação de negócio após uma dúvida ou descoberta, gerando nova versão e impacto explícito sobre a especificação técnica, protótipo e lotes.

## Objetivos

- Tornar inequívoco quem decide negócio, tecnologia, UI e execução.
- Evitar que o Executor invente requisitos ou que o Coordenador decida regras de produto.
- Preservar o pacote mínimo de contexto por papel e por lote.
- Manter o roteamento por complexidade e risco já definido.
- Adicionar Gemini como opção de modelo/provedor sem prometer troca quando a ferramenta não confirmar a seleção.
- Manter equivalência funcional entre Codex e Claude.

## Não objetivos

- Criar uma nova camada de agente para cada especialidade técnica.
- Permitir que o PO escolha stack por preferência sem análise técnica.
- Alterar a exigência de auditoria para riscos críticos.
- Reescrever a documentação de projetos consumidores.
- Fazer integração externa ou configurar credenciais de Gemini.

## Regras de autoridade

| Decisão | Dono | Encaminhamento |
|---|---|---|
| Problema, objetivo, escopo, regras, prioridade e aceite | PO | Decisão humana quando Classe C |
| Arquitetura, stack, dados, integrações e infraestrutura | Projetista Técnico | Consulta o PO quando mudar escopo/custo/risco |
| Layout, fluxo visual, estados e acessibilidade | Prototipador | Consulta o PO quando alterar regra/escopo |
| Fila, dependências, modelo e delegação | Coordenador | Não decide negócio nem arquitetura sem base |
| Código e testes de um lote | Executor | Bloqueia e aciona o dono quando faltar definição |

## Fluxo aprovado

```text
PO: especificação de negócio vN
  -> Projetista Técnico: arquitetura, stack, infra e lotes
  -> Prototipador: telas, estados e aceite visual
  -> Coordenador: fila, modelo e pacote mínimo
  -> Executor: implementação e validação

Dúvida de negócio: Executor/Coordenador -> PO
Mudança de negócio: PO vN+1 -> análise de impacto técnico/visual
Dúvida técnica: Executor/Coordenador -> Projetista Técnico
Dúvida visual: Executor/Coordenador -> Prototipador
```

Nenhum lote dependente de uma especificação alterada volta a `LIVRE` antes da análise de impacto e da atualização das referências `RN`, `RF`, `DEC`, `TEL` e do plano de entrega aplicáveis.

## Economia de tokens e roteamento de modelos

A matriz existente permanece normativa:

| Perfil | Nível padrão | Regra |
|---|---|---|
| Documento simples, consolidação e ajustes locais | Econômico | PO, Coordenador e documentação podem usar o menor modelo capaz |
| CRUD, especificação comum e tela sem risco especial | Padrão/Equilibrado | Projetista, Prototipador e Executor usam contexto focado |
| Integrações, arquitetura multi-módulo e bugs complexos | Avançado | Escalar apenas após análise real e, em regra, duas tentativas distintas |
| Auth, permissões, RLS, multi-tenant, migração, pagamentos, concorrência/estoque | Topo/Máxima Capacidade | Auditoria independente obrigatória |

Gemini será adicionado como **provedor/modelo elegível por nível**, não como exceção à matriz. O roteador deverá:

- selecionar Gemini somente quando a ferramenta confirmar que ele está disponível;
- registrar modelo recomendado e modelo efetivo quando a seleção não puder ser confirmada;
- nunca usar Gemini econômico para risco crítico;
- permitir Gemini para análise, especificação, prototipação, coordenação ou auditoria conforme capacidade comprovada;
- exigir modelo independente para auditoria crítica, quando disponível;
- não enviar contexto integral entre papéis.

Cada handoff usará o menor pacote suficiente:

- **PO**: briefing, objetivos, restrições e evidências de negócio;
- **Projetista Técnico**: especificação aprovada do PO, baseline técnica e riscos relevantes;
- **Prototipador**: requisitos, fluxos, telas afetadas e regras visuais;
- **Coordenador**: estado atual, fila, dependências e critérios de roteamento;
- **Executor**: ID do lote, objetivo, critérios, referências, arquivos-alvo e restrições;
- **Auditor**: objetivo, critérios, diff e testes.

## Artefatos e compatibilidade

- Criar um prompt de PO e uma rota explícita para ele.
- Dividir os prompts de projeto novo e ajuste em definição de negócio e projeto técnico, preservando compatibilidade textual quando possível.
- Atualizar o roteamento, manual operacional, README, comandos e referências duplicadas em `core`, `codex` e `claude`.
- Atualizar a matriz para mencionar Gemini de forma neutra, sem nomes de modelos específicos que possam ficar obsoletos.
- Manter `designer-ui-ux-prototipador.md`, `coordenador.md` e `executor.md` como papéis existentes, alterando apenas fronteiras e handoffs necessários.
- Adicionar validações/scripts para detectar referências desatualizadas, arquivos ausentes e divergência entre as duas superfícies.

## Abordagens consideradas

### 1. Evolução mínima

Adicionar o PO, mas manter o Projetista como papel híbrido. Tem menor custo inicial, porém mantém sobreposição e não resolve totalmente a autoridade sobre tecnologia.

### 2. Separação explícita — escolhida

PO, Projetista Técnico, Prototipador, Coordenador e Executor com contratos claros e pacotes mínimos. É a opção escolhida por equilibrar governança, economia de tokens e compatibilidade com a estrutura atual.

### 3. Especialização completa

Separar Produto, Arquitetura, Infra, Dados, Segurança, QA e UX. Pode atender organizações grandes, mas adiciona handoffs, custo e contexto sem necessidade neste plugin.

## Sequência de implementação

1. Criar o contrato do PO e as referências de negócio.
2. Reposicionar Projetista Novo/Ajuste como especificação técnica após aprovação do PO.
3. Atualizar roteamento e comandos nas superfícies Codex e Claude.
4. Atualizar Coordenador, Prototipador, Executor, manual e README.
5. Adicionar Gemini à matriz e aos registros de capacidade efetiva.
6. Atualizar scripts de validação e executar testes de instalação/consistência.

## Decisões deixadas para a implementação

- Nome final dos comandos do PO, mantendo aliases compatíveis quando possível.
- Formato exato do arquivo de especificação de negócio, preferencialmente versionado e referenciado por `RN/RF/DEC`.
- Como representar a disponibilidade de Gemini sem acoplar o plugin a uma CLI específica.
- Quais trechos dos prompts legados podem ser preservados como compatibilidade e quais precisam ser normativos.

