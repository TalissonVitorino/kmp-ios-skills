# Skills de Sustentação (Fase 1) — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Entregar as 6 skills de sustentação contínua + o roteador do fluxo + um app de amostra KMP/iOS que serve de campo de provas test-gated, reposicionando a biblioteca de "gerar código" para "desenvolvimento mobile contínuo e consistente".

**Architecture:** O app de amostra (shared KMP + Android/Compose + iOS/SwiftUI) é a fundação: suas suítes de teste são o oráculo dos gates. Sobre ele, 6 skills de sustentação (Agent Skills no padrão superpowers) e 1 roteador que as encadeia no fluxo de 7 passos. Skills instrucionais ganham um **eval** de auto-ativação/comportamento; skills com enforcement real ganham um **script verificador** que roda contra o app de amostra.

**Tech Stack:** Claude Agent Skills (SKILL.md + progressive disclosure); Kotlin Multiplatform (Ktor, SQLDelight, Koin, kotlinx.serialization); Jetpack Compose (Android); SwiftUI (iOS); testes kotlin.test/JUnit5 + MockK + Turbine (shared) e XCTest (iOS); bash para scripts verificadores; `claude plugin eval` para evals de skill.

**Spec:** `/Users/talissonvitorino/Downloads/2026-11-12-biblioteca-skills-mobile-design.md`

## Global Constraints

- Formato: Agent Skills — `SKILL.md` com progressive disclosure (metadados sempre carregados, corpo sob demanda, referências linkadas só quando necessário).
- Idioma do conteúdo das skills: **inglês**; docs de projeto e conversa em **PT-BR**.
- Fonte de verdade local: `~/.claude/skills/`. Publicação: `github.com/TalissonVitorino/kmp-ios-skills`.
- Commits/MRs: **nome do desenvolvedor apenas** — sem `Co-Authored-By`, sem "Generated with".
- Foco **KMP + iOS**; Android entra como alvo do KMP (UI nativa: Compose no Android, SwiftUI no iOS, shared em `commonMain`).
- Reusar padrão superpowers: texto imperativo no `SKILL.md`, handoff nominal (cada passo invoca o próximo pelo nome).
- "Menos, porém melhores": nenhuma skill nova duplica uma existente; cada uma declara suas vizinhas.
- Gate é comando real (script/teste/eval), nunca promessa de prosa.

## Review Focus

- **Auto-ativação fraca:** o agente não dispara a skill porque a `description` é vaga → cada skill tem um eval de trigger (coberto nas tasks 3–8).
- **Enforcement só-prosa:** o agente "promete" mas não roda o gate → gates das skills #1/#2/#4 são scripts executáveis contra o app (tasks 5–7).
- **Repo sem suíte de testes:** a skill de refatoração test-gated roda onde não há testes → comportamento esperado: recusar/avisar em vez de refatorar às cegas (task 6).
- **`expect` sem `actual` fora de `iosMain`:** o `actual` existe em outro source set e o check marca falso-positivo → o verificador varre todos os targets `actual` (task 7).
- **Paleta "AA" que quebra em dark mode / estados:** contraste passa no tema claro mas falha em dark ou em pressed/disabled → o verificador valida os dois temas e os estados (task 5).

---

### Task 1: App de amostra — módulo shared (KMP)

**Files:**
- Create: `sample-app/shared/src/commonMain/kotlin/dev/kmpskills/sample/model/Item.kt`
- Create: `sample-app/shared/src/commonMain/kotlin/dev/kmpskills/sample/data/ItemApi.kt` (Ktor)
- Create: `sample-app/shared/src/commonMain/kotlin/dev/kmpskills/sample/data/ItemRepository.kt` (Ktor + SQLDelight cache)
- Create: `sample-app/shared/src/commonMain/kotlin/dev/kmpskills/sample/ui/ItemListViewModel.kt`
- Create: `sample-app/shared/src/commonMain/sqldelight/dev/kmpskills/sample/Item.sq`
- Create: `sample-app/shared/src/commonMain/kotlin/dev/kmpskills/sample/platform/Platform.kt` (`expect`)
- Create: `sample-app/shared/src/androidMain/.../platform/Platform.android.kt` (`actual`)
- Create: `sample-app/shared/src/iosMain/.../platform/Platform.ios.kt` (`actual`)
- Test: `sample-app/shared/src/commonTest/kotlin/dev/kmpskills/sample/ItemRepositoryTest.kt`
- Test: `sample-app/shared/src/commonTest/kotlin/dev/kmpskills/sample/ItemListViewModelTest.kt`

**Interfaces:**
- Produces: `data class Item(val id: String, val title: String, val done: Boolean)`; `interface ItemRepository { fun items(): Flow<List<Item>>; suspend fun refresh() }`; `class ItemListViewModel(repo: ItemRepository)` com `val state: StateFlow<ItemListState>` e `ItemListState(items, isLoading, error)`; `expect fun platformName(): String`.

- [ ] **Step 1: Write failing tests** — `ItemRepositoryTest` (refresh popula cache, erro de rede expõe estado de erro) e `ItemListViewModelTest` (loading→loaded via Turbine, retry após erro). Use fake `ItemApi` + in-memory SQLDelight driver.
- [ ] **Step 2: Run tests, verify they fail** — `./gradlew :shared:testDebugUnitTest`. Esperado: FAIL (tipos indefinidos).
- [ ] **Step 3: Implement** `Item`, `Item.sq`, `ItemApi`, `ItemRepository`, `ItemListViewModel`, `expect/actual platformName()` com as assinaturas do bloco Interfaces.
- [ ] **Step 4: Run tests, verify they pass** — mesmo comando. Esperado: PASS.
- [ ] **Step 5: Commit** — `git commit -m "feat(sample): shared KMP module with tested repository and view model"`.

---

### Task 2: App de amostra — UIs nativas (Android Compose + iOS SwiftUI)

**Files:**
- Create: `sample-app/androidApp/src/main/kotlin/.../ItemListScreen.kt` (Compose)
- Create: `sample-app/androidApp/src/main/kotlin/.../theme/Theme.kt` (tokens de cor)
- Create: `sample-app/iosApp/iosApp/ItemListView.swift` (SwiftUI)
- Create: `sample-app/iosApp/iosApp/Theme.swift` (tokens de cor espelhando Android)
- Test: `sample-app/androidApp/src/androidTest/.../ItemListScreenTest.kt` (Compose UI test)
- Test: `sample-app/iosApp/iosAppTests/ItemListViewTests.swift` (XCTest/ViewInspector)

**Interfaces:**
- Consumes: `ItemListViewModel` e `ItemListState` (Task 1).
- Produces: telas de lista nas duas plataformas com os mesmos estados (loading/error/success), tokens de cor nomeados idênticos nos dois temas, e rótulos de acessibilidade pareados (`contentDescription` ↔ `accessibilityLabel`). Estes pares e tokens são o alvo de enforcement das tasks 5 e 7.

- [ ] **Step 1: Write failing UI tests** — Compose: mostra os 3 estados e expõe `contentDescription` no item. iOS: idem com `accessibilityLabel`.
- [ ] **Step 2: Run, verify fail.**
- [ ] **Step 3: Implement** as telas e os arquivos de tema com tokens nomeados e rótulos de a11y pareados.
- [ ] **Step 4: Run, verify pass.**
- [ ] **Step 5: Commit** — `feat(sample): Android Compose and iOS SwiftUI list screens with paired a11y`.

---

### Task 3: Skill `version-anchoring` (#3 — ancoragem de versão)

**Files:**
- Create: `~/.claude/skills/version-anchoring/SKILL.md`
- Create: `~/.claude/skills/version-anchoring/scripts/check-symbols.sh` (reusa a lógica do `check-versions.sh` já publicado)
- Test: `~/.claude/skills/version-anchoring/evals/version-anchoring.eval.json`

**Interfaces:**
- Produces: procedimento "leia version catalog / `Package.swift` → pine o contexto → verifique o símbolo existe antes de emitir a chamada". Consumido pelo roteador (Task 8) no passo 2 do fluxo.

- [ ] **Step 1: Write the eval** — cenário: pedido que usa API de lib da stack; esperado: a skill lê a versão pinada e recusa símbolo inexistente (anti-slopsquatting).
- [ ] **Step 2: Run eval, verify fail** — `claude plugin eval version-anchoring`. Esperado: FAIL (skill ausente).
- [ ] **Step 3: Write `SKILL.md`** (description com triggers de versão/dependência) e adaptar `check-symbols.sh` para validar um símbolo contra a versão resolvida.
- [ ] **Step 4: Run eval + script contra o sample-app, verify pass.**
- [ ] **Step 5: Commit** — `feat(skill): version-anchoring`.

---

### Task 4: Skill `mobile-adrs` (#5 — captura contínua de decisões)

**Files:**
- Create: `~/.claude/skills/mobile-adrs/SKILL.md`
- Create: `~/.claude/skills/mobile-adrs/templates/adr-template.md`
- Test: `~/.claude/skills/mobile-adrs/evals/mobile-adrs.eval.json`

**Interfaces:**
- Produces: detecção de decisão mid-session (ex.: escolher SQLDelight vs Room, expect/actual vs interface) → grava ADR KMP-aware em `docs/adr/`. Consumido pelo roteador no passo 7.

- [ ] **Step 1: Write the eval** — cenário com uma decisão arquitetural implícita; esperado: um ADR criado com contexto/decisão/consequência, sem referências alucinadas.
- [ ] **Step 2: Run eval, verify fail.**
- [ ] **Step 3: Write `SKILL.md` + template.**
- [ ] **Step 4: Run eval, verify pass.**
- [ ] **Step 5: Commit** — `feat(skill): mobile-adrs`.

---

### Task 5: Skill `design-tokens-a11y` (#4 — tokens acessíveis WCAG-AA)

**Files:**
- Create: `~/.claude/skills/design-tokens-a11y/SKILL.md`
- Create: `~/.claude/skills/design-tokens-a11y/scripts/check-contrast.sh` (contraste WCAG-AA)
- Test: `~/.claude/skills/design-tokens-a11y/scripts/check-contrast.test.sh`
- Test: `~/.claude/skills/design-tokens-a11y/evals/design-tokens-a11y.eval.json`

**Interfaces:**
- Consumes: arquivos de tema do sample-app (Task 2).
- Produces: seleção opinativa de paleta AA + enforcement vivo; `check-contrast.sh <tokens>` sai 0 se todos os pares texto/fundo passam AA **nos dois temas e nos estados** (default/pressed/disabled), 1 se algum falha.

- [ ] **Step 1: Write `check-contrast.test.sh`** — paleta boa passa; paleta que falha só em dark/pressed é reprovada (Review Focus).
- [ ] **Step 2: Run, verify fail** (script ausente).
- [ ] **Step 3: Implement `check-contrast.sh`** (razão de contraste WCAG; varre claro+escuro+estados) e o `SKILL.md`.
- [ ] **Step 4: Run test + rodar contra os temas do sample-app, verify pass.**
- [ ] **Step 5: Commit** — `feat(skill): design-tokens-a11y`.

---

### Task 6: Skill `continuous-refactoring` (#1 — refatoração test-gated)

**Files:**
- Create: `~/.claude/skills/continuous-refactoring/SKILL.md`
- Create: `~/.claude/skills/continuous-refactoring/references/mobile-smells.md` (catálogo de smells KMP/Compose/SwiftUI)
- Test: `~/.claude/skills/continuous-refactoring/evals/continuous-refactoring.eval.json`

**Interfaces:**
- Consumes: a suíte de testes do sample-app (Tasks 1–2) como gate; o catálogo de smells.
- Produces: passes pequenos interleaved que só entram com suíte verde; se não houver testes no projeto, **recusa e avisa** (Review Focus).

- [ ] **Step 1: Write the eval** — (a) código com smell + testes verdes → refatora e re-roda testes; (b) projeto sem testes → recusa com aviso.
- [ ] **Step 2: Run eval, verify fail.**
- [ ] **Step 3: Write `SKILL.md`** (gate = rodar os testes do projeto; nenhum refactor sem verde) e `mobile-smells.md`.
- [ ] **Step 4: Run eval contra o sample-app, verify pass.**
- [ ] **Step 5: Commit** — `feat(skill): continuous-refactoring`.

---

### Task 7: Skill `cross-platform-consistency` (#2 — consistência KMP)

**Files:**
- Create: `~/.claude/skills/cross-platform-consistency/SKILL.md`
- Create: `~/.claude/skills/cross-platform-consistency/scripts/check-expect-actual.sh`
- Create: `~/.claude/skills/cross-platform-consistency/scripts/check-a11y-parity.sh`
- Test: `~/.claude/skills/cross-platform-consistency/scripts/check-expect-actual.test.sh`
- Test: `~/.claude/skills/cross-platform-consistency/evals/cross-platform-consistency.eval.json`

**Interfaces:**
- Consumes: árvore de source sets e telas do sample-app.
- Produces: `check-expect-actual.sh` lista todo `expect` sem `actual` correspondente, **varrendo todos os targets** (androidMain/iosMain/jvmMain…), não só iosMain (Review Focus); `check-a11y-parity.sh` casa `contentDescription` (Compose) com `accessibilityLabel` (SwiftUI) por tela.

- [ ] **Step 1: Write `check-expect-actual.test.sh`** — `expect` com `actual` só em jvmMain mas faltando em iosMain → reporta; `actual` presente em todos → silêncio.
- [ ] **Step 2: Run, verify fail.**
- [ ] **Step 3: Implement os dois scripts + `SKILL.md`.**
- [ ] **Step 4: Run test + rodar contra o sample-app (deve passar limpo), verify pass.**
- [ ] **Step 5: Commit** — `feat(skill): cross-platform-consistency`.

---

### Task 8: Skill `mobile-flow` (roteador + mapa de composição — #6 e Camada 0)

**Files:**
- Create: `~/.claude/skills/mobile-flow/SKILL.md` (roteador dos 7 passos, padrão `using-superpowers`)
- Create: `~/.claude/skills/mobile-flow/references/skill-graph.md` (interligações: quem chama quem)
- Test: `~/.claude/skills/mobile-flow/evals/mobile-flow.eval.json`

**Interfaces:**
- Consumes: as skills das Tasks 3–7 (por nome) + as skills de implementação existentes relevantes.
- Produces: encadeamento conversa→pesquisa→plano→UI/UX→implementação(+refatoração/consistência)→verificação→ADR, cada passo invocando o próximo pelo nome; `skill-graph.md` declara as arestas (ex.: `mobile-flow` → `version-anchoring` no passo 2; passo 4 → `design-tokens-a11y`; passo 5 ⟳ `continuous-refactoring` + `cross-platform-consistency`; passo 7 → `mobile-adrs`).

- [ ] **Step 1: Write the eval** — um pedido de feature mobile dispara o fluxo e, no ponto certo, invoca as skills das Tasks 3–7 na ordem declarada.
- [ ] **Step 2: Run eval, verify fail.**
- [ ] **Step 3: Write `SKILL.md`** (roteador imperativo com handoff nominal) e `skill-graph.md`.
- [ ] **Step 4: Run eval end-to-end contra o sample-app, verify pass.**
- [ ] **Step 5: Commit** — `feat(skill): mobile-flow router and composition graph`.

---

## Notas de execução

- **Ordem de dependência:** Task 1 → 2 (fundação) antes de 5/6/7 (enforcement precisa do app). Tasks 3 e 4 são independentes (podem ir cedo). Task 8 por último (interliga todas).
- **Decisões de builder (minhas, confirme se discordar):** app de amostra com **uma** feature (lista+detalhe) é suficiente como fixture; UI nativa por plataforma (Compose/SwiftUI, não Compose iOS) para exercitar a lacuna #2; roteador e mapa de composição entregues juntos numa skill (`mobile-flow`) em vez de duas.
- **Fase 2 (fora deste plano):** curadoria/fusão das 108 skills de implementação e sua interligação ao `skill-graph.md`.
