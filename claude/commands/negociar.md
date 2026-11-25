---
description: Define e valida a especificação de negócio antes do projeto técnico.
---

## Objetivo

Aplicar o papel Product Owner (PO) ao briefing ou demanda recebida, produzindo uma especificação de negócio versionada e pronta para aprovação.

## Contexto

Leia `${CLAUDE_PLUGIN_ROOT}/skills/framework-projeto/SKILL.md` e siga a rota **Negociar**. Consulte `${CLAUDE_PLUGIN_ROOT}/skills/framework-projeto/references/product-owner.md` e somente os documentos de negócio necessários.

## Ativação

Atue como PO para `$ARGUMENTS`. Defina objetivo, escopo, requisitos, regras, permissões de negócio, critérios de aceite, riscos e divergências. Não escolha stack, arquitetura ou infraestrutura.

## Parada

Entregue `NEGOCIO-vN` e pare em `AGUARDANDO APROVAÇÃO DO NEGÓCIO`, `NEGÓCIO APROVADO` ou `AGUARDA DECISÃO HUMANA`. Após aprovação, encaminhe somente o pacote mínimo ao Projetista Técnico.
