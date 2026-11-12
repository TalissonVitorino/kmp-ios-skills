# Design — Biblioteca de skills de desenvolvimento mobile contínuo (KMP + iOS)

> Status: **rascunho pra aprovação**. Nada é construído antes do seu "ok".
> Data: 2026-11-12. Autor: Talisson (com Claude como par).

---

## 1. Intenção e o porquê

Hoje você tem 108 skills de altíssima qualidade, mas quase todas na **camada que
mais rápido se deprecia**: "implementar API X da plataforma Y". A própria
pesquisa (relatório `Panorama de agent skills para mobile`) mostra que essa
camada é commodity e perde valor a cada retreino do modelo — é a política
declarada do próprio Google de aposentar skills quando os modelos passam nos
evals sem elas.

O que **não** se deprecia, e que ninguém especializou para mobile/KMP, é a
camada de **sustentação contínua do código**: refatorar, manter consistência
entre plataformas, ancorar versões, registrar o porquê das decisões, e compor
tudo isso num fluxo. É aí que mora o espaço em branco defensável.

A intenção deste projeto é **reposicionar a biblioteca** de "gerar código novo"
para "**desenvolvimento mobile contínuo, enforçado e consistente entre
plataformas**" — um fluxo de engenharia guiado que trabalha do **seu jeito**
(suas habilidades de editar código e de pensar com rigor), publicado para
ajudar a comunidade KMP/iOS, que hoje não tem nenhuma referência autoritativa.

**Por que agora:** a pesquisa está fresca, a biblioteca já existe e está
atualizada, e o mercado ainda não publicou nenhuma referência mobile/KMP de
sustentação contínua. A janela está aberta.

---

## 2. Objetivos / Não-objetivos / Anti-objetivos

### Objetivos
- Um **fluxo guiado** mobile/KMP que não "vibe-coda": conversa → pesquisa →
  plano → UI/UX → implementação com aderência estrita a doc → verificação →
  documentação do porquê.
- Fechar as **6 lacunas de sustentação** da pesquisa como skills de primeira
  classe (ver §6).
- **Curar** as 108 skills para "menos, porém melhores": fundir sobreposições,
  atualizar, e **interligar** (cada skill chama a próxima pelo nome).
- Capricho real em **UI/UX e cores** com acessibilidade (WCAG-AA) enforçada nas
  duas stacks (Compose + SwiftUI).
- Tudo **verificável**: um campo de provas test-gated no próprio repo.

### Não-objetivos
- **Não** reconstruir o orquestrador de 7 passos do zero — reusamos o padrão do
  superpowers (texto imperativo em `SKILL.md` + progressive disclosure + handoff
  nominal).
- **Não** cobrir Android-only ou iOS-only como foco central; o centro de
  gravidade é **KMP + iOS**, com Android entrando como alvo do KMP.
- **Não** manter a camada "API mais nova" como diferencial — ela vira camada
  descartável/substituível, não o coração do produto.

### Anti-objetivos (o que tornaria isto um fracasso, mesmo "funcionando")
- Virar "mais uma pasta de prompt templates" sem composição real.
- Skills que só corrigem knowledge-cutoff e expiram no próximo modelo.
- Uma biblioteca grande demais pra navegar, onde o agente não sabe qual skill
  usar (o problema de descoberta/limite que a pesquisa cita).
- Enforcement que o agente ignora porque é "promessa de prompt" e não gate real.

---

## 3. Restrições

- **Formato:** Claude Agent Skills — `SKILL.md` com progressive disclosure
  (metadados sempre carregados, corpo sob demanda, arquivos linkados só quando
  necessário). A qualidade do campo `description` é o que faz a auto-ativação
  funcionar.
- **Idioma:** conteúdo das skills em **inglês** (alcance da comunidade); nossa
  conversa e os docs de projeto em **PT-BR**. As suas skills de processo pessoal
  em português (`curar-historico-de-commits`) permanecem.
- **Publicação:** repo existente `github.com/TalissonVitorino/kmp-ios-skills`.
  Fonte de verdade local continua `~/.claude/skills/`.
- **Commits/MRs:** nome do desenvolvedor apenas — sem `Co-Authored-By`, sem
  "Generated with" (sua regra permanente).
- **Descoberta:** mirar um conjunto ativo enxuto; a pesquisa registra que skills
  de projeto além de ~28 somem silenciosamente. Mesmo sendo biblioteca global,
  adotamos "menos, porém melhores" como princípio duro.

---

## 4. Arquitetura proposta — 4 camadas

```
┌─────────────────────────────────────────────────────────────┐
│  CAMADA 0 — Orquestração (reusa padrão superpowers)          │
│  1 skill-roteador: encadeia o fluxo e chama as skills certas │
├─────────────────────────────────────────────────────────────┤
│  CAMADA 1 — Sustentação contínua (O DIFERENCIAL — §6)        │
│  6 skills novas: refatoração, consistência, versão,          │
│  design-tokens-a11y, ADRs, meta-composição                   │
├─────────────────────────────────────────────────────────────┤
│  CAMADA 2 — Processo guiado (os 7 passos — §5)               │
│  skills de requisitos, pesquisa, plano, UI/UX, verificação   │
├─────────────────────────────────────────────────────────────┤
│  CAMADA 3 — Implementação (as 108 curadas → menos+melhores)  │
│  SwiftUI/Compose/KMP, atualizadas e interligadas             │
└─────────────────────────────────────────────────────────────┘
```

A novidade do produto é a **Camada 1** costurada **dentro** do fluxo da Camada 2
— não como skills soltas que o usuário invoca de vez em quando, mas como gates
que disparam nos momentos certos do fluxo.

---

## 5. O fluxo guiado (os seus 7 passos)

Espelha o padrão superpowers, especializado nas fronteiras mobile/KMP. Cada
passo termina invocando o próximo pelo nome.

1. **Conversa / requisitos** — levanta o "quê e porquê" antes de qualquer
   código (anti-vibe por construção).
2. **Pesquisa de docs/novidades** — ancora versões da stack
   (Kotlin/KMP/Compose/Ktor/Koin/SwiftUI/SPM) e busca docs version-scoped
   (Context7 MCP está disponível no ambiente). → usa a **skill de ancoragem de
   versão** (Camada 1, #3).
3. **Plano / arquitetura** — decisões de módulo, expect/actual, navegação, DI.
4. **UI/UX + cores** — seleção de paleta acessível e tokens. → usa a **skill de
   design-tokens-a11y** (Camada 1, #4).
5. **Implementação** — aderência estrita a doc, sem vibe-code. →
   **⟳ refatoração contínua test-gated** (Camada 1, #1) roda em passes pequenos
   *interleaved* entre 5 e 6, e **consistência cross-platform** (#2) roda como
   check pré/pós-geração nas fronteiras `commonMain ↔ androidMain ↔ iosMain` e
   `Compose ↔ SwiftUI`.
6. **Verificação** — testes como gate real (não checkmark interpretado).
7. **Documentação do porquê** — captura decisões em **ADRs mobile-aware**
   (Camada 1, #5) ao longo de todo o fluxo, não só no fim.

Tudo costurado pela **meta-skill de composição** (#6).

---

## 6. As 6 skills de sustentação (o diferencial)

Rankeadas por (sub-atendimento × valor), conforme a pesquisa.

**#1 — Refatoração contínua guiada, test-gated, com "smells" de mobile/KMP**
(carro-chefe). Roda em passes pequenos no meio do fluxo. O gate é **rodar os
testes** (padrão TORS: nenhum refactor entra sem suíte verde). Catálogo de
smells específicos: recomposição desnecessária em Compose, `@Observable` mal
usado, god-ViewModels, `expect/actual` vazando detalhe de plataforma, etc.

**#2 — Consistência cross-platform / enforcement de idiomas.** Índice de
convenções do projeto + check pré/pós-geração nas fronteiras KMP. Pega o modo de
falha #1 do KMP: `commonMain` gerado sem o `actual` correspondente em `iosMain`.
Inclui paridade `accessibilityLabel` (SwiftUI) ↔ `contentDescription` (Compose)
e aderência ao tipo `Result` do time.

**#3 — Ancoragem de versão de biblioteca** (mais fácil, retorno imediato). Lê o
version catalog / `Package.swift`, pina o contexto, verifica o símbolo existe
antes de emitir a chamada. Mitiga "slopsquatting" (~19,7% de pacotes sugeridos
por LLM são fictícios). Reaproveita o script de auditoria que já criamos.

**#4 — Seleção + enforcement de design tokens acessíveis (WCAG-AA)** (seu
caminho UI/UX-first). Seleção opinativa de paleta AA acoplada a enforcement vivo
em Compose theming **e** SwiftUI. White space genuíno — ninguém faz seleção de
cor accessibility-first ligada a enforcement de código nas duas stacks.

**#5 — Captura contínua de decisões → ADRs mobile-aware.** Detecta decisão
mid-session e registra o porquê, KMP-aware. Contra-ataca a "dívida invisível" do
vibe coding.

**#6 — Meta-skill de composição/orquestração da biblioteca.** A cola que faz os
passos 1–7 encadearem de fato: declara interligações entre as skills (ex.:
`kmp-di → koin-patterns`; `design-tokens-a11y → accessibility-patterns`),
resolve ordem e conflito. Resolve um problema que o ecossistema admite não ter.

---

## 7. Curadoria das 108 → "menos, porém melhores"

Princípios (o plano detalhará a lista completa):
- **Fundir sobreposições.** Ex.: `swift-concurrency` + `swift-concurrency-6-2`;
  `swiftui-patterns` + `swiftui-expert-skill` + `swiftui-observation`;
  `perfetto-sql` + `perfetto-trace-analysis`.
- **Generalizar o que ficou amarrado ao o.pick.** `verificar-antes-do-mr`
  menciona `opick-frontend-mob` explicitamente — vira genérica KMP.
- **Rebaixar a camada descartável.** Skills de "API mais nova" ficam, mas
  marcadas como camada substituível, não como coração.
- **Interligar.** Toda skill ganha um bloco "relacionadas" apontando pras
  vizinhas por nome (progressive disclosure vivo).

---

## 8. Validação sem o o.pick

Como o o.pick saiu (inclusive como oráculo de testes), proponho substituí-lo por:
- **App de amostra KMP + iOS** mínimo dentro do repo (um "fixture" com 2–3
  features reais: lista, detalhe, formulário, cobrindo rede + persistência + UI
  nas duas plataformas).
- **Seus próprios testes** nesse app como oráculo test-gated pro diferencial #1.
- **Evals de skill** (o padrão `plugin eval`/`skill-doctor`) pra medir
  auto-ativação e aderência.

Isso dá evidência de qualidade **que hoje ninguém publicou** para mobile/KMP — e
não depende de um codebase privado.

---

## 9. Decisões que eu tomei (marque o que discordar)

1. Reusar padrão superpowers em vez de reconstruir orquestrador.
2. Conteúdo das skills em inglês; docs/conversa em PT.
3. App de amostra no repo como campo de provas (no lugar do o.pick).
4. Foco KMP+iOS; Android entra via KMP.
5. "Menos, porém melhores" como princípio duro de curadoria.

---

## 10. O que fica a cargo do plano (próxima etapa)

- Lista exata de fusões/cortes das 108.
- `SKILL.md` de cada uma das 6 novas skills (conteúdo).
- Estrutura do app de amostra e das suítes de teste.
- Ordem de implementação e dependências entre skills.

---

## 11. Decisões resolvidas (aprovadas em 2026-11-12)

1. **Nome/posicionamento:** mantém `kmp-ios-skills`. O reposicionamento é de
   conteúdo, não de nome.
2. **Escopo da primeira entrega:** começamos pelas **6 skills de sustentação +
   o roteador** (o diferencial puro, menor risco). A curadoria das 108 fica pra
   a segunda fase.
3. **App de amostra:** sim — investimos num app de amostra KMP+iOS no repo como
   campo de provas test-gated.
