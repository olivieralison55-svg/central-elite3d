# Ajustes do CX — Tasks

## Execution Protocol (MANDATORY -- do not skip)

Implement these tasks with the `tlc-spec-driven` skill: **activate it by name and follow its Execute flow and Critical Rules.** Do not search for skill files by filesystem path. The skill is the source of truth for the full flow (per-task cycle, sub-agent delegation, adequacy review, Verifier, discrimination sensor).

**If the skill cannot be activated, STOP and tell the user - do not proceed without it.**

**Test count contract.** Every `Test count:` line in this file uses the literal shape `Test count: N → M`. As contagens abaixo são estimativas a partir da suíte de hoje (895 testes, `pnpm test` em 24/11/2026); cada task troca a sua pelo número medido no commit (lição L-002).

**Blast radius.** Aprovar estas tasks autoriza código e commits locais. Aplicar migration em produção, rodar SQL em produção e fazer deploy pedem o ok do Lucas para cada ação.

---

**Design**: `.specs/features/ajustes-cx/design.md`
**Status**: Draft

---

## Test Coverage Matrix

> Generated from codebase, project guidelines, and spec - confirm before Execute. Guidelines found: `vitest.config.ts`, `src/test/` (fixtures e render), `CLAUDE.md` do projeto (graphify). Sem limiar de cobertura configurado: vale o padrão forte.

| Code Layer | Required Test Type | Coverage Expectation | Location Pattern | Run Command |
| ---------- | ------------------ | -------------------- | ---------------- | ----------- |
| Regra pura (`src/lib/*.ts`) | unit | Todos os ramos; 1:1 com os ACs; cada edge case listado | `src/lib/*.test.ts` | `pnpm vitest run src/lib/<arquivo>.test.ts` |
| Porta de dados (`src/lib/data/*.ts`) | unit | Chamada certa ao cliente falso, sucesso, 0 linhas e erro | `src/lib/data/*.test.ts` | `pnpm vitest run src/lib/data/<arquivo>.test.ts` |
| Componente (`src/components/**/*.tsx`) | unit (render) | Cada AC visível: papel com e sem capacidade, estado vazio, erro | `src/components/**/*.test.tsx` | `pnpm vitest run <arquivo>.test.tsx` |
| Migration SQL, diagnóstico SQL | none | — (build gate; aplicação em produção com ok do Lucas) | `supabase/migrations/`, `scripts/diagnostico/` | build gate |
| Edge function Deno | none | — (sem runner Deno no repo; `deno check` + invocação manual) | `supabase/functions/` | `deno check supabase/functions/sync-google-calendar/index.ts` |
| Docs (spec, AD, relatório) | none | — | `docs/`, `.specs/` | build gate |

## Gate Check Commands

> Generated from codebase - confirm before Execute.

| Gate Level | When to Use | Command |
| ---------- | ----------- | ------- |
| Quick | Task com teste unitário | `pnpm vitest run <arquivo de teste> && pnpm typecheck` |
| Full | Task de tela que fecha uma história | `pnpm typecheck && pnpm test` |
| Build | Fim de fase, migration, edge function, docs | `pnpm typecheck && pnpm test && pnpm build` |

---

## Execution Plan

Phases are ordered and run sequentially - each phase completes before the next begins, and tasks within a phase execute in order.

### Phase 1: Situação Migrado (Ajuste 01)

Banco primeiro, depois a regra pura, depois as telas.

```
T1 → T2 → T3 → T4 → T5 → T6 → T7 → T8 → T9 → T10
```

### Phase 2: Exclusão definitiva de agendamento (Ajuste 02)

Banco, porta de escrita, sync e tela.

```
T11 → T12 → T13 → T14 → T15
```

### Phase 3: Acompanhamento de "sem sessão há +30 dias" (Ajuste 03)

Banco, leitura, regra pura, escrita e tela.

```
T16 → T17 → T18 → T19 → T20 → T21 → T22
```

### Phase 4: Envio e reenvio do NPS (Ajuste 06)

Banco, leitura, regra pura, escrita e tela.

```
T23 → T24 → T25 → T26 → T27 → T28 → T29 → T30 → T31
```

### Phase 5: Conferência dos indicadores (Ajustes 04 e 05)

Diagnóstico só de leitura, a regra explícita na tela e o relatório.

```
T32 → T33 → T34 → T35
```

### Phase 6: Engajamento (Ajuste 07) — só depois da validação da liderança

Bloqueada até a liderança responder pesos, faixas e fórmulas (Assumptions da spec). Resposta diferente do padrão reabre a spec antes daqui.

```
T36 → T37 → T38 → T39
```

---

## Task Breakdown

### T1: Ler em produção o CHECK de `situacao`, o trigger `sync_cancelado_situacao` e as policies de `sessoes`

**What**: PoC: rodar `pg_get_constraintdef`, `pg_get_functiondef` e `select * from pg_policies where tablename='sessoes'` só de leitura e registrar o resultado na seção Risks do design
**Where**: `.specs/features/ajustes-cx/design.md`
**Depends on**: None (a fase anterior já terminou)
**Reuses**: —
**Requirement**: SIT-05, SIT-11, AGD-04

**Tools**:

- MCP: NONE
- Skill: NONE

**Done when**:

- [x] Nome e definição do CHECK de `situacao` (ou "não existe") anotados
- [x] Corpo do trigger anotado, com o veredito: `migrado` sai `cancelado = false` sem mudar o trigger, ou não
- [x] Policies de `delete` de `sessoes` anotadas, com o veredito para `admin`
- [x] Nenhuma escrita em produção
- [x] Gate check passes: Build
- [x] Test count: 895 → 895

**Tests**: none
**Gate**: build

**Commit**: `docs(specs): record production constraints for ajustes-cx`

---

### T2: Migration da situação `migrado` e do plano contratado

**What**: `plano_contratado`, CHECK dos 4 valores (derruba o existente pelo nome lido na T1), CHECK do plano obrigatório e, se a T1 mandar, o trigger reescrito
**Where**: `supabase/migrations/20261124a_situacao_migrado.sql`
**Depends on**: T1
**Reuses**: padrão `if not exists` de `20261029_mentores_do_cadastro.sql`
**Requirement**: SIT-05, SIT-11

**Tools**:

- MCP: NONE
- Skill: NONE

**Done when**:

- [x] `situacao in ('ativo','pausado','cancelado','migrado')`
- [x] `situacao = 'migrado'` com plano nulo, `''` ou `'  '` é recusado; com `'Vitalício'` passa
- [x] Idempotente (roda duas vezes sem erro)
- [ ] Aplicar em produção só com o ok explícito do Lucas
- [x] Gate check passes: Build
- [x] Test count: 895 → 895

**Tests**: none
**Gate**: build

**Commit**: `feat(db): accept migrado situation with required plan`

---

### T3: `plano_contratado` no schema de `mentorados`

**What**: Campo `plano_contratado: z.string().nullable()` no Zod de `mentorados`
**Where**: `src/lib/data/esquemas.ts`
**Depends on**: T2
**Reuses**: `ESQUEMAS.mentorados`
**Requirement**: SIT-06

**Tools**:

- MCP: NONE
- Skill: NONE

**Done when**:

- [x] Linha com `plano_contratado` nulo e com texto passa no schema
- [x] Linha sem a coluna (view do mentor) continua passando
- [x] Gate check passes: Quick
- [x] Test count: 895 → 897

**Tests**: unit
**Gate**: quick

**Commit**: `feat(data): read plano_contratado from mentorados`

---

### T4: `salvarSituacao` grava o plano só em `migrado`

**What**: Payload ganha `plano_contratado`: aparado em `migrado`, `null` em `ativo`, `pausado`, `cancelado`; a pausa segue igual
**Where**: `src/lib/data/escritas.ts`
**Depends on**: T3
**Reuses**: molde da pausa em `salvarSituacao`
**Requirement**: SIT-06, SIT-07, SIT-08

**Tools**:

- MCP: NONE
- Skill: NONE

**Done when**:

- [x] `migrado` + `'  Vitalício '` grava `'Vitalício'`
- [x] `ativo`, `pausado` e `cancelado` gravam `plano_contratado: null` (um teste por valor)
- [x] `pausado` mantém `pausado_em` e `retorno_previsto` como hoje
- [x] Gate check passes: Quick
- [x] Test count: 897 → 902

**Tests**: unit
**Gate**: quick

**Commit**: `feat(ficha): save the contracted plan with the migrado situation`

---

### T5: Filtro `migrados` em `FILTROS`

**What**: Entrada `migrados` que casa só `situacaoDe(m) === 'migrado'`; `ehAtivo` continua falso para `migrado`
**Where**: `src/lib/mentorados.ts`
**Depends on**: T4
**Reuses**: `FILTROS`, `situacaoDe`
**Requirement**: SIT-10, SIT-11

**Tools**:

- MCP: NONE
- Skill: NONE

**Done when**:

- [x] Fixture com um mentorado de cada situação: `migrados` devolve só o migrado
- [x] `ehAtivo` de um migrado é `false`
- [x] `ativos`, `pausados`, `cancelados` não trazem o migrado
- [x] Gate check passes: Quick
- [x] Test count: 902 → 905

**Tests**: unit
**Gate**: quick

**Commit**: `feat(mentorados): filter migrated mentees`

---

### T6: Selo `migrado` em `SituacaoMentorado`

**What**: Ramo `migrado` com o texto "migrado"
**Where**: `src/components/modules/comum/celulas.tsx`
**Depends on**: T5
**Reuses**: ramos `pausado`/`cancelado`
**Requirement**: SIT-09

**Tools**:

- MCP: NONE
- Skill: NONE

**Done when**:

- [x] Render de um migrado mostra "migrado"
- [x] Ativo continua sem selo
- [x] Gate check passes: Quick
- [x] Test count: 905 → 907

**Tests**: unit (render)
**Gate**: quick

**Commit**: `feat(ui): show the migrado badge`

---

### T7: Campo "Plano contratado" na aba Cadastro

**What**: `migrado` em `SITUACOES`; campo de texto só com `migrado`; salvar sem plano mostra "Informe o plano contratado" e não chama a escrita
**Where**: `src/components/modules/ficha/aba-cadastro.tsx`
**Depends on**: T6
**Reuses**: bloco condicional da pausa
**Requirement**: SIT-01, SIT-02, SIT-03, SIT-04, SIT-06

**Tools**:

- MCP: NONE
- Skill: NONE

**Done when**:

- [x] O select lista Ativo, Pausado, Cancelado, Migrado, nessa ordem
- [x] Campo visível só em `migrado`; oculto em `ativo`, `pausado`, `cancelado`
- [x] Plano vazio e só espaços: mensagem e 0 chamadas à escrita
- [x] Ficha de um migrado abre com o plano preenchido
- [x] Gate check passes: Quick
- [x] Test count: 907 → 911

**Tests**: unit (render)
**Gate**: quick

**Commit**: `feat(ficha): ask for the contracted plan when migrating`

---

### T8: Opção "Somente migrados" na tela Mentorados

**What**: Entrada no `FILTROS` da tela
**Where**: `src/components/modules/mentorados/mentorados.tsx`
**Depends on**: T7
**Reuses**: `FILTROS` da tela
**Requirement**: SIT-09, SIT-10

**Tools**:

- MCP: NONE
- Skill: NONE

**Done when**:

- [x] A opção aparece e lista só o migrado da fixture
- [x] O nome aparece sem alteração, com o selo
- [x] Gate check passes: Quick
- [x] Test count: 911 → 913

**Tests**: unit (render)
**Gate**: quick

**Commit**: `feat(mentorados): add the migrated filter option`

---

### T9: `numeros.migrados` no painel

**What**: Contagem de `situacaoDe === 'migrado'`
**Where**: `src/lib/painel.ts`
**Depends on**: T8
**Reuses**: `numeros.pausados`
**Requirement**: SIT-11, SIT-12

**Tools**:

- MCP: NONE
- Skill: NONE

**Done when**:

- [x] Fixture com 1 migrado: `migrados = 1`, `ativos` não o conta
- [x] Gate check passes: Quick
- [x] Test count: 913 → 914

**Tests**: unit
**Gate**: quick

**Commit**: `feat(dashboard): count migrated mentees`

---

### T10: Legenda do card de ativos com migrados

**What**: Caption "N pausado(s) · N cancelado(s) · N migrado(s)"
**Where**: `src/components/modules/dashboard/dashboard.tsx`
**Depends on**: T9
**Reuses**: `StatCard` existente
**Requirement**: SIT-12

**Tools**:

- MCP: NONE
- Skill: NONE

**Done when**:

- [x] Render mostra "1 migrado(s)"
- [x] Gate check passes: Full
- [x] Test count: 914 → 915

**Tests**: unit (render)
**Gate**: full

**Commit**: `feat(dashboard): show migrated count on the active card`

---

### T11: Migration de `sessoes_descartadas` e da rpc `excluir_sessao`

**What**: Tabela, RLS e a função `security invoker` que descarta o evento e apaga a sessão numa transação
**Where**: `supabase/migrations/20261124b_sessoes_descartadas.sql`
**Depends on**: None (a fase anterior já terminou)
**Reuses**: RLS com `get_my_role()` de `20261013_circle_presencas.sql`
**Requirement**: AGD-04, AGD-08

**Tools**:

- MCP: NONE
- Skill: NONE

**Done when**:

- [x] Sessão com `google_event_id`: some e o evento entra na tabela
- [x] Sem `google_event_id`: some e nada entra
- [x] Sessão inexistente ou recusada: exceção e nenhum descarte
- [x] Descartar o mesmo evento duas vezes não duplica (`on conflict do nothing`)
- [ ] Aplicar em produção só com o ok explícito do Lucas
- [x] Gate check passes: Build
- [x] Test count: 915 → 915

**Tests**: none
**Gate**: build

**Commit**: `feat(db): discard google events of deleted sessions`

---

### T12: `delSessao` chama a rpc

**What**: `db.rpc('excluir_sessao', { p_id })`, com o id devolvido conferido pelo Zod; erro vira `ok: false`
**Where**: `src/lib/data/escritas.ts`
**Depends on**: T11
**Reuses**: `adotarOrfas` (rpc + Zod)
**Requirement**: AGD-04, AGD-07, AGD-08, AGD-09

**Tools**:

- MCP: NONE
- Skill: NONE

**Done when**:

- [x] Sucesso devolve `ok: true`
- [x] Erro da rpc devolve `ok: false` com a mensagem
- [x] A chamada passa só o id pedido (nenhuma outra sessão)
- [x] Gate check passes: Quick
- [x] Test count: 915 → 916

**Tests**: unit
**Gate**: quick

**Commit**: `fix(sessoes): delete sessions through the discarding rpc`

---

### T13: Sync pula evento descartado

**What**: Consulta dos descartados antes do laço (`throw` se falhar), `continue` no laço, `descartadas` no JSON
**Where**: `supabase/functions/sync-google-calendar/index.ts`
**Depends on**: T12
**Reuses**: laço de eventos existente
**Requirement**: AGD-06

**Tools**:

- MCP: NONE
- Skill: NONE

**Done when**:

- [x] Evento descartado não cria nem atualiza sessão
- [x] Falha na consulta derruba a rodada com erro
- [ ] `deno check` sem erro; invocação manual devolve `descartadas` (`deno check --node-modules-dir=none` sem erro; a invocação manual exige deploy, pendente do ok do Lucas)
- [x] Gate check passes: Build
- [x] Test count: 916 → 916

**Tests**: none
**Gate**: build

**Commit**: `fix(sync): skip google events whose session was deleted`

---

### T14: Excluir na fila "Aguardando confirmação" da tela Sessões

**What**: Coluna Excluir só no bloco aguardando e só com `excluir`; `ConfirmDialog` com mentorado, etapa e data; `useEscrita('excluir', delSessao)`
**Where**: `src/components/modules/sessoes/sessoes.tsx`
**Depends on**: T13
**Reuses**: `ConfirmDialog` de `aba-sessoes.tsx`
**Requirement**: AGD-01, AGD-02, AGD-03, AGD-05, AGD-08

**Tools**:

- MCP: NONE
- Skill: NONE

**Done when**:

- [x] `admin` vê a coluna; `diretoria` e `mentor` não
- [x] Blocos agendadas e concluídas sem a coluna
- [x] Clicar abre o diálogo e não chama a escrita; confirmar chama com o id da linha
- [x] Erro: a linha fica e o toast aparece
- [x] Gate check passes: Full
- [x] Test count: 916 → 920

**Tests**: unit (render)
**Gate**: full

**Commit**: `feat(sessoes): delete awaiting sessions from the sessions screen`

---

### T15: AD-014: sessão excluída não volta pelo sync

**What**: Decisão: evento descartado + rpc, as opções B e C recusadas e por quê
**Where**: `docs/decisions/014-sessao-excluida-nao-volta-pelo-sync.md`
**Depends on**: T14
**Reuses**: formato de `013-mentores-vem-do-cadastro.md`
**Requirement**: AGD-06

**Tools**:

- MCP: NONE
- Skill: NONE

**Done when**:

- [x] Título, status, data e as três opções com o veredito
- [x] Gate check passes: Build
- [x] Test count: 920 → 920

**Tests**: none
**Gate**: build

**Commit**: `docs(decisions): add AD-014 deleted session stays deleted`

---

### T16: Migration de `acompanhamento_sem_sessao`

**What**: Tabela com `referencia`, CHECK dos 5 status e RLS (`select` autenticado; escrita `admin`)
**Where**: `supabase/migrations/20261124c_acompanhamento_sem_sessao.sql`
**Depends on**: None (a fase anterior já terminou)
**Reuses**: migrations de 13/10
**Requirement**: ACP-02, ACP-08, ACP-09

**Tools**:

- MCP: NONE
- Skill: NONE

**Done when**:

- [x] Status fora dos 5 é recusado
- [x] Excluir o mentorado leva a linha
- [ ] Aplicar em produção só com o ok explícito do Lucas
- [x] Gate check passes: Build
- [x] Test count: 920 → 920

**Tests**: none
**Gate**: build

**Commit**: `feat(db): store follow-up status of idle mentees`

---

### T17: Schema e `Dataset.acompanhamentos`

**What**: Zod da tabela, tipo `Acompanhamento`, campo no `Dataset` e nas fixtures
**Where**: `src/lib/data/esquemas.ts`
**Depends on**: T16
**Reuses**: `ESQUEMAS`, `src/test/fixtures.ts`
**Requirement**: ACP-02

**Tools**:

- MCP: NONE
- Skill: NONE

**Done when**:

- [x] Status fora do enum é descartado pelo `validarLinhas`
- [x] Fixtures compilam com o campo novo
- [x] Gate check passes: Quick
- [x] Test count: 920 → 922

**Tests**: unit
**Gate**: quick

**Commit**: `feat(data): type the follow-up rows`

---

### T18: Carga de `acompanhamento_sem_sessao`

**What**: `lista(...)` para todos os papéis em `carregarTudo`
**Where**: `src/lib/data/leituras.ts`
**Depends on**: T17
**Reuses**: `lista` existente
**Requirement**: ACP-08

**Tools**:

- MCP: NONE
- Skill: NONE

**Done when**:

- [ ] `carregarTudo` devolve as linhas para `admin`, `diretoria` e `mentor`
- [ ] Gate check passes: Quick
- [ ] Test count: 927 → 928

**Tests**: unit
**Gate**: quick

**Commit**: `feat(data): load follow-up rows`

---

### T19: `acompanhamentoDe` e `dataDoContato`

**What**: Status vigente pela `referencia` e data automática em "Contato realizado"
**Where**: `src/lib/acompanhamento.ts`
**Depends on**: T18
**Reuses**: —
**Requirement**: ACP-02, ACP-04, ACP-05, ACP-07

**Tools**:

- MCP: NONE
- Skill: NONE

**Done when**:

- [ ] `STATUS_ACOMPANHAMENTO` tem os 5 na ordem: Pendente de contato, Contato realizado, Sem resposta, Aguardando agendamento, Agendado
- [ ] Sem registro → pendente e `null`
- [ ] Registro de outra `referencia` → pendente e `null`
- [ ] Mesma `referencia` → o status e a data gravados
- [ ] "Contato realizado" → hoje, mesmo com data anterior; qualquer outro status → mantém a data
- [ ] Gate check passes: Quick
- [ ] Test count: 928 → 936

**Tests**: unit
**Gate**: quick

**Commit**: `feat(acompanhamento): derive the follow-up status per entry`

---

### T20: `Risco` com `ref` e acompanhamento

**What**: `semSessao30` devolve a referência e o painel anexa `acompanhamentoDe`; a regra de entrada não muda
**Where**: `src/lib/painel.ts`
**Depends on**: T19
**Reuses**: `semSessao30`
**Requirement**: ACP-01, ACP-04, ACP-05

**Tools**:

- MCP: NONE
- Skill: NONE

**Done when**:

- [ ] Os testes de entrada existentes passam sem mudança
- [ ] Item com registro vigente traz o status; com registro antigo, pendente
- [ ] Gate check passes: Quick
- [ ] Test count: 936 → 939

**Tests**: unit
**Gate**: quick

**Commit**: `feat(dashboard): attach follow-up status to idle mentees`

---

### T21: `salvarAcompanhamento`

**What**: Upsert por `mentorado_id` com `referencia`, `status`, `ultimo_contato`; nenhuma outra tabela
**Where**: `src/lib/data/escritas.ts`
**Depends on**: T20
**Reuses**: `conferir`, upsert de `salvarMarco`
**Requirement**: ACP-08, ACP-09, ACP-11

**Tools**:

- MCP: NONE
- Skill: NONE

**Done when**:

- [ ] Upsert em `acompanhamento_sem_sessao` com `onConflict: 'mentorado_id'`
- [ ] Nenhuma chamada a `mentorados` ou `sessoes`
- [ ] 0 linhas ou erro → `ok: false`
- [ ] Gate check passes: Quick
- [ ] Test count: 939 → 942

**Tests**: unit
**Gate**: quick

**Commit**: `feat(acompanhamento): save follow-up status`

---

### T22: Colunas Status e Último contato na lista +30

**What**: Select editável com `editarMentorado`, texto sem; data sempre só leitura; Contatar mantido
**Where**: `src/components/modules/dashboard/dashboard.tsx`
**Depends on**: T21
**Reuses**: `ListaAtencao`, `Select`, `fmtD`
**Requirement**: ACP-02, ACP-03, ACP-06, ACP-07, ACP-10, ACP-11

**Tools**:

- MCP: NONE
- Skill: NONE

**Done when**:

- [ ] `admin` edita; `diretoria` e `mentor` veem texto
- [ ] Trocar o status chama `salvarAcompanhamento` com a data de `dataDoContato` (hoje só em "Contato realizado")
- [ ] "—" sem data
- [ ] Botão Contatar continua na linha
- [ ] Gate check passes: Full
- [ ] Test count: 942 → 947

**Tests**: unit (render)
**Gate**: full

**Commit**: `feat(dashboard): track follow-up of idle mentees`

---

### T23: Migration de `nps_envios`

**What**: Tabela append-only com índice por sessão e RLS (`select` admin/diretoria, `insert` admin)
**Where**: `supabase/migrations/20261124d_nps_envios.sql`
**Depends on**: None (a fase anterior já terminou)
**Reuses**: migrations de 13/10
**Requirement**: NPS-05, NPS-10, NPS-12

**Tools**:

- MCP: NONE
- Skill: NONE

**Done when**:

- [ ] Sem policy de `update` e `delete`
- [ ] Excluir a sessão ou o mentorado leva as tentativas
- [ ] Aplicar em produção só com o ok explícito do Lucas
- [ ] Gate check passes: Build
- [ ] Test count: 947 → 947

**Tests**: none
**Gate**: build

**Commit**: `feat(db): record nps send attempts`

---

### T24: Schema e `Dataset.npsEnvios`

**What**: Zod da tabela, tipo `NpsEnvio`, campo no `Dataset` e nas fixtures
**Where**: `src/lib/data/esquemas.ts`
**Depends on**: T23
**Reuses**: `ESQUEMAS`, fixtures
**Requirement**: NPS-10

**Tools**:

- MCP: NONE
- Skill: NONE

**Done when**:

- [ ] Linha válida passa; sem `sessao_id` é descartada
- [ ] Gate check passes: Quick
- [ ] Test count: 947 → 949

**Tests**: unit
**Gate**: quick

**Commit**: `feat(data): type nps send attempts`

---

### T25: Carga de `nps_envios`

**What**: `doCompleto(() => lista(...))`, como `nps_respostas`
**Where**: `src/lib/data/leituras.ts`
**Depends on**: T24
**Reuses**: carga de `nps_respostas`
**Requirement**: NPS-06

**Tools**:

- MCP: NONE
- Skill: NONE

**Done when**:

- [ ] `admin` e `diretoria` recebem; `mentor` não consulta a tabela
- [ ] Gate check passes: Quick
- [ ] Test count: 949 → 951

**Tests**: unit
**Gate**: quick

**Commit**: `feat(data): load nps send attempts`

---

### T26: Constantes do reenvio

**What**: `PRAZO_REENVIO_NPS_DIAS = 10` e `LINK_PESQUISA_SESSAO = 'https://forms.gle/T3LXnbaPWt1LL8B47'` (enviado pelo CX em 24/11)
**Where**: `src/lib/constantes.ts`
**Depends on**: T25
**Reuses**: `LINK_PESQUISA_EXP`
**Requirement**: NPS-02, NPS-07

**Tools**:

- MCP: NONE
- Skill: NONE

**Done when**:

- [ ] `LINK_PESQUISA_SESSAO` começa com `https://`
- [ ] Gate check passes: Quick
- [ ] Test count: 951 → 952

**Tests**: unit
**Gate**: quick

**Commit**: `feat(nps): add resend window and session survey link`

---

### T27: `estadoEnvio` e `mensagemNps`

**What**: Estado da pendência pela última tentativa da sessão e o texto padrão
**Where**: `src/lib/nps.ts`
**Depends on**: T26
**Reuses**: `diaSP`
**Requirement**: NPS-02, NPS-06, NPS-07, NPS-09, NPS-10, NPS-11, NPS-12

**Tools**:

- MCP: NONE
- Skill: NONE

**Done when**:

- [ ] Sem tentativa → `pendente_envio`, 0 tentativas
- [ ] Tentativa com 0 e 9 dias → `aguardando`; com 10 dias → `recontatar`
- [ ] Segunda tentativa recomeça a contagem
- [ ] Tentativa de outra sessão não conta
- [ ] Mensagem usa o primeiro nome, etapa, mentor e link; nulos não viram "null"
- [ ] Gate check passes: Quick
- [ ] Test count: 952 → 961

**Tests**: unit
**Gate**: quick

**Commit**: `feat(nps): derive send state per session`

---

### T28: `linkWhatsappComTexto`

**What**: `wa.me` com `?text=` codificado; link http(s) gravado sem texto; resto `null`
**Where**: `src/lib/links.ts`
**Depends on**: T27
**Reuses**: `linkWhatsapp`
**Requirement**: NPS-02, NPS-03

**Tools**:

- MCP: NONE
- Skill: NONE

**Done when**:

- [ ] Número BR → `https://wa.me/55…?text=…` com acentos codificados
- [ ] Link https gravado → o próprio link
- [ ] Texto qualquer → `null`
- [ ] Gate check passes: Quick
- [ ] Test count: 961 → 964

**Tests**: unit
**Gate**: quick

**Commit**: `feat(links): open whatsapp with a prefilled message`

---

### T29: `pesquisas` aplica as tentativas

**What**: Linhas `aguardando` saem da lista e do contador; as outras levam estado, tentativas e última data; resposta encerra
**Where**: `src/lib/painel.ts`
**Depends on**: T28
**Reuses**: `pesquisas`
**Requirement**: NPS-01, NPS-05, NPS-06, NPS-07, NPS-08, NPS-12

**Tools**:

- MCP: NONE
- Skill: NONE

**Done when**:

- [ ] Regra de pendência atual intacta (testes existentes)
- [ ] Tentativa de 3 dias: fora da lista e do `npsSessao`
- [ ] Tentativa de 10 dias sem resposta: volta como `recontatar`
- [ ] Resposta depois da tentativa: fora
- [ ] Gate check passes: Quick
- [ ] Test count: 964 → 968

**Tests**: unit
**Gate**: quick

**Commit**: `feat(dashboard): hide nps pending rows while awaiting a reply`

---

### T30: `registrarEnvioNps`

**What**: Insert em `nps_envios` com mentorado, sessão e `enviado_em` de quem chama
**Where**: `src/lib/data/escritas.ts`
**Depends on**: T29
**Reuses**: `conferir`
**Requirement**: NPS-05, NPS-09, NPS-10

**Tools**:

- MCP: NONE
- Skill: NONE

**Done when**:

- [ ] Insert com os 3 campos
- [ ] Nunca `update`/`delete`
- [ ] Erro → `ok: false`
- [ ] Gate check passes: Quick
- [ ] Test count: 968 → 971

**Tests**: unit
**Gate**: quick

**Commit**: `feat(nps): record a survey send`

---

### T31: Contatar, Marcar como enviado e estado na lista de NPS

**What**: Colunas Status, Tentativas e Último envio; botão Contatar com mensagem; Marcar como enviado com `editarMentorado`
**Where**: `src/components/modules/dashboard/dashboard.tsx`
**Depends on**: T30
**Reuses**: Contatar da lista `risco`
**Requirement**: NPS-02, NPS-03, NPS-04, NPS-05, NPS-09, NPS-11

**Tools**:

- MCP: NONE
- Skill: NONE

**Done when**:

- [ ] Contatar abre `wa.me` com o texto; sem número, o selo
- [ ] `admin` vê Marcar como enviado; `diretoria` não
- [ ] Clicar chama `registrarEnvioNps` com hoje
- [ ] Status "Pendente de envio" e "Sem resposta — Recontatar"
- [ ] Gate check passes: Full
- [ ] Test count: 971 → 976

**Tests**: unit (render)
**Gate**: full

**Commit**: `feat(dashboard): send and resend the nps survey`

---

### T32: Diagnóstico de implementação

**What**: Ativos sem implementação concluída cruzados com `circle_presencas` com erro, encontros não concluídos (separando Circle de lançamento à mão, que cobre o Google Meet) e presença antes do fechamento
**Where**: `scripts/diagnostico/implementacao.sql`
**Depends on**: None (a fase anterior já terminou)
**Reuses**: regra de `implementacaoDe`
**Requirement**: IMP-01, IMP-02

**Tools**:

- MCP: NONE
- Skill: NONE

**Done when**:

- [ ] Só `select`/`with` (grep sem `insert|update|delete|alter|drop`)
- [ ] Gate check passes: Build
- [ ] Test count: 976 → 976

**Tests**: none
**Gate**: build

**Commit**: `chore(diagnostico): add implementation attendance check`

---

### T33: Diagnóstico de marcos

**What**: Referência do indicador, último `updated_at` e a causa por mentorado
**Where**: `scripts/diagnostico/marcos.sql`
**Depends on**: T32
**Reuses**: regra de `semSubida30`
**Requirement**: MRC-01, MRC-02

**Tools**:

- MCP: NONE
- Skill: NONE

**Done when**:

- [ ] Só `select`/`with`
- [ ] Coluna `causa` com os 3 valores do design
- [ ] Gate check passes: Build
- [ ] Test count: 976 → 976

**Tests**: none
**Gate**: build

**Commit**: `chore(diagnostico): add milestone indicator check`

---

### T34: Regra explícita na lista de marcos

**What**: `dica` da lista `sem-subida` com o texto do MRC-03
**Where**: `src/components/modules/dashboard/dashboard.tsx`
**Depends on**: T33
**Reuses**: `dica` das listas
**Requirement**: MRC-03

**Tools**:

- MCP: NONE
- Skill: NONE

**Done when**:

- [ ] Render mostra o texto exato do MRC-03
- [ ] Gate check passes: Full
- [ ] Test count: 976 → 977

**Tests**: unit (render)
**Gate**: full

**Commit**: `feat(dashboard): state the milestone rule`

---

### T35: Relatório da conferência

**What**: Rodar os dois SQL em produção (leitura) e escrever cada divergência, a causa e a correção proposta
**Where**: `docs/planejamento/conferencia-implementacao-marcos.md`
**Depends on**: T34
**Reuses**: —
**Requirement**: IMP-03, MRC-04

**Tools**:

- MCP: NONE
- Skill: NONE

**Done when**:

- [ ] Cada mentorado divergente com primeiro nome e inicial, sem e-mail
- [ ] Causa e correção por linha
- [ ] Correções viram emenda desta spec, não código nesta task
- [ ] Gate check passes: Build
- [ ] Test count: 977 → 977

**Tests**: none
**Gate**: build

**Commit**: `docs(planejamento): report implementation and milestone check`

---

### T36: `janela` e `engajamentoDe`

**What**: Janela, os 4 critérios, aplicabilidade, média ponderada renormalizada e faixa
**Where**: `src/lib/engajamento.ts`
**Depends on**: None (a fase anterior já terminou)
**Reuses**: `agruparGrupo`, `ehGrupo`, `sessoes1a1De`
**Requirement**: ENG-02, ENG-03, ENG-04, ENG-05, ENG-06, ENG-07, ENG-08, ENG-09, ENG-12

**Tools**:

- MCP: NONE
- Skill: NONE

**Done when**:

- [ ] Janela de 90 com fechamento antigo = 90 dias; com fechamento de 20 dias atrás = 20
- [ ] 1:1 com 2 concluídas em 90 dias = 2/3
- [ ] Implementação e plantão: presenças ÷ encontros, limitados a 100%; sem encontro, não aplicável
- [ ] Marcos: meses com faturamento ÷ meses inteiros
- [ ] Pesos 0.40/0.25/0.20/0.15 renormalizados; arredondamento meio para cima
- [ ] Faixas nos limites 24/25, 49/50, 74/75
- [ ] Nenhum critério → "Sem dados suficientes"
- [ ] Gate check passes: Quick
- [ ] Test count: 977 → 991

**Tests**: unit
**Gate**: quick

**Commit**: `feat(engajamento): score mentee engagement`

---

### T37: `distribuicao`

**What**: Só ativos, contagem por faixa, sem dados à parte, lista ascendente
**Where**: `src/lib/engajamento.ts`
**Depends on**: T36
**Reuses**: `ehAtivo`
**Requirement**: ENG-01, ENG-10

**Tools**:

- MCP: NONE
- Skill: NONE

**Done when**:

- [ ] `pausado`, `cancelado` e `migrado` fora
- [ ] Contagens das 4 faixas e de sem dados batem com a fixture
- [ ] Lista do menor para o maior
- [ ] Gate check passes: Quick
- [ ] Test count: 991 → 995

**Tests**: unit
**Gate**: quick

**Commit**: `feat(engajamento): summarize engagement bands`

---

### T38: Seção Engajamento

**What**: Filtro 30/60/90, `BarChart` das faixas, contagem sem dados, tabela com os critérios por linha
**Where**: `src/components/modules/dashboard/engajamento.tsx`
**Depends on**: T37
**Reuses**: `BarChart`, `ChartCard`, `SegmentedControl`, `DataTable`
**Requirement**: ENG-02, ENG-10, ENG-11

**Tools**:

- MCP: NONE
- Skill: NONE

**Done when**:

- [ ] Padrão 90; trocar para 30 recalcula
- [ ] Abrir a linha mostra os 4 critérios com valor, peso e aplicabilidade
- [ ] Gate check passes: Quick
- [ ] Test count: 995 → 999

**Tests**: unit (render)
**Gate**: quick

**Commit**: `feat(dashboard): add the engagement section component`

---

### T39: Montar a seção no Dashboard

**What**: `<Engajamento />` no Dashboard
**Where**: `src/components/modules/dashboard/dashboard.tsx`
**Depends on**: T38
**Reuses**: seções existentes
**Requirement**: ENG-10

**Tools**:

- MCP: NONE
- Skill: NONE

**Done when**:

- [ ] A seção aparece no Dashboard para os 3 papéis
- [ ] Gate check passes: Build
- [ ] Test count: 999 → 1000

**Tests**: unit (render)
**Gate**: build

**Commit**: `feat(dashboard): show engagement on the dashboard`

---

## Phase Execution Map

```
Phase 1 → Phase 2 → Phase 3 → Phase 4 → Phase 5 → Phase 6

Phase 1:  T1 → T2 → T3 → T4 → T5 → T6 → T7 → T8 → T9 → T10
Phase 2:  T11 → T12 → T13 → T14 → T15
Phase 3:  T16 → T17 → T18 → T19 → T20 → T21 → T22
Phase 4:  T23 → T24 → T25 → T26 → T27 → T28 → T29 → T30 → T31
Phase 5:  T32 → T33 → T34 → T35
Phase 6:  T36 → T37 → T38 → T39
```

Execution is strictly sequential. 39 tasks → ~6 batches de sub-agente (oferta antes do Execute). A Fase 6 só roda com a resposta da liderança.

Feature total — Test count: 895 → 1000
