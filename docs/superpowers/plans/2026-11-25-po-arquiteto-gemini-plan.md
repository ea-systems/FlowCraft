# PO, Projetista Técnico e Gemini Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Separar negócio e tecnologia no Framework de Projeto, adicionar a rota de PO e incluir Gemini na matriz de modelos sem aumentar o contexto enviado aos agentes.

**Architecture:** `core/` será a fonte normativa. As referências Codex e Claude serão cópias exatas dos arquivos normativos. O novo PO produzirá a especificação de negócio; Projetista Novo/Ajuste consumirá essa especificação e produzirá a solução técnica; Coordenador, Prototipador e Executor receberão apenas seus pacotes mínimos.

**Tech Stack:** Markdown, PowerShell, manifests JSON, scripts de validação existentes.

**Spec:** `docs/superpowers/specs/2026-11-25-po-arquiteto-gemini-design.md`

## Global Constraints

- Preservar a matriz existente de complexidade/risco e auditoria crítica.
- Gemini é provedor elegível por nível, não exceção à matriz.
- Não afirmar troca de modelo sem confirmação da ferramenta.
- Manter equivalência entre `core`, `codex` e `claude`.
- Não enviar histórico integral entre papéis.
- Não alterar projetos consumidores nem configurar credenciais externas.

## Review Focus

- A rota de PO precisa ser acionável e não confundir PO com Projetista Técnico; coberta pelo teste de pacote e busca de referências.
- Nenhuma cópia normativa pode divergir de `core`; coberta por `validate-package.ps1`.
- Gemini não pode virar atalho para risco crítico; coberto por inspeção da matriz nos prompts de PO e Coordenador.
- Dúvidas de negócio precisam voltar ao PO e dúvidas técnicas ao Projetista; coberto por busca de contratos nos papéis.
- O instalador precisa continuar funcionando nos alvos Codex e Claude; coberto por `test-install.ps1`.

### Task 1: Criar contrato normativo do PO

**Files:**
- Create: `core/product-owner.md`
- Create: `codex/skills/framework-projeto/references/product-owner.md`
- Create: `claude/skills/framework-projeto/references/product-owner.md`

**Interfaces:**
- Produces: papel `PO`, saída de especificação de negócio versionada, handoff para Projetista Técnico e protocolo de revisão.

- [ ] Definir missão, autoridade, não autoridade e portão de aprovação do PO.
- [ ] Definir formato mínimo de saída com `OBJ`, `RN`, `RF`, `DEC`, critérios de aceite, riscos e versão.
- [ ] Definir roteamento de dúvidas e impacto quando o PO altera a especificação.
- [ ] Incluir pacote mínimo de contexto e regra de modelos/tokens.
- [ ] Copiar o arquivo normativo para Codex e Claude.

### Task 2: Reposicionar os Projetistas como camada técnica

**Files:**
- Modify: `core/projetista-novo.md`
- Modify: `core/projetista-ajuste.md`
- Modify: `codex/skills/framework-projeto/references/projetista-novo.md`
- Modify: `codex/skills/framework-projeto/references/projetista-ajuste.md`
- Modify: `claude/skills/framework-projeto/references/projetista-novo.md`
- Modify: `claude/skills/framework-projeto/references/projetista-ajuste.md`

**Interfaces:**
- Consumes: especificação de negócio aprovada pelo `product-owner.md`.
- Produces: arquitetura, stack, infraestrutura, dados, integrações, protótipos encaminhados e lotes técnicos.

- [ ] Alterar identidade e portões para exigir especificação de negócio aprovada, preservando aliases de compatibilidade.
- [ ] Remover autoridade implícita do Projetista sobre objetivos e regras não aprovadas.
- [ ] Manter estudo técnico, custos, baseline, prototipação e plano de entrega sob responsabilidade técnica.
- [ ] Encaminhar mudanças de escopo/regra ao PO e registrar impacto.
- [ ] Sincronizar as cópias normativas.

### Task 3: Atualizar roteamento, comandos e skill

**Files:**
- Modify: `core/manual-operacional.md`
- Modify: `codex/skills/framework-projeto/SKILL.md`
- Modify: `codex/skills/framework-projeto/references/roteamento.md`
- Modify: `claude/skills/framework-projeto/SKILL.md`
- Modify: `claude/skills/framework-projeto/references/roteamento.md`
- Create: `claude/commands/negociar.md`
- Modify: `claude/commands/projetar.md`
- Modify: `claude/commands/ajustar.md`

**Interfaces:**
- Produces: modo `Negociar/Especificar Negócio`, comando `/framework-projeto:negociar` e transição PO -> Projetista.

- [ ] Adicionar rota explícita para o PO e referência mínima necessária.
- [ ] Atualizar os modos existentes para apontar a especificação de negócio antes da camada técnica.
- [ ] Documentar compatibilidade dos comandos legados `projetar` e `ajustar`.
- [ ] Manter a precedência de lote e os portões humanos.

### Task 4: Atualizar coordenação, prototipação e execução

**Files:**
- Modify: `core/coordenador.md`
- Modify: `core/designer-ui-ux-prototipador.md`
- Modify: `core/executor.md`
- Modify: `codex/skills/framework-projeto/references/coordenador.md`
- Modify: `codex/skills/framework-projeto/references/designer-ui-ux-prototipador.md`
- Modify: `codex/skills/framework-projeto/references/executor.md`
- Modify: `claude/skills/framework-projeto/references/coordenador.md`
- Modify: `claude/skills/framework-projeto/references/designer-ui-ux-prototipador.md`
- Modify: `claude/skills/framework-projeto/references/executor.md`

**Interfaces:**
- Consumes: especificação de negócio do PO e especificação técnica do Projetista.
- Produces: encaminhamento correto de `DV-XX`, pacote mínimo de lote e registro de modelo efetivo.

- [ ] Fazer o Coordenador acionar PO para lacunas de negócio e Projetista para lacunas técnicas.
- [ ] Atualizar o Prototipador para não alterar negócio e consultar o PO quando houver impacto.
- [ ] Atualizar o Executor para bloquear requisitos ambíguos e encaminhar pelo Coordenador.
- [ ] Adicionar Gemini à matriz como opção confirmável por nível, mantendo risco crítico e auditoria independente.
- [ ] Sincronizar cópias normativas.

### Task 5: Atualizar documentação pública e validações

**Files:**
- Modify: `README.md`
- Modify: `LEIA-ME_MANUAL_DE_USO.md`
- Modify: `scripts/validate-package.ps1`
- Modify: `scripts/test-install.ps1`

**Interfaces:**
- Produces: documentação operacional, manifesto validado e testes de instalação cobrindo a nova referência do PO.

- [ ] Documentar o fluxo de cinco papéis e o uso de Gemini sem acoplamento a CLI.
- [ ] Incluir `product-owner.md` na lista de arquivos normativos e obrigatórios do validador.
- [ ] Incluir a referência do PO no teste de instalação/estrutura.
- [ ] Executar validação de pacote e teste de instalação.

### Task 6: Revisão final e consistência

**Files:**
- Review: todos os arquivos alterados nas tarefas 1–5

- [ ] Confirmar que cada referência Codex/Claude é byte-a-byte equivalente à fonte `core` correspondente.
- [ ] Confirmar que não restaram referências que atribuam regras de negócio ao Projetista ou Coordenador.
- [ ] Confirmar que Gemini aparece como capacidade roteável, sem remover as exigências de risco.
- [ ] Executar os scripts finais e relatar limitações do ambiente.

