# Ajustes do CX Validation

**Date**: 2026-12-02
**Spec**: `.specs/features/ajustes-cx/spec.md`
**Diff range**: `90c8cf3..063cc95` (37 commits)
**Verifier**: independent sub-agent (author ≠ verifier)

**Round**: 2 of 3 (re-verification).

> Round 1 (tip `7ab2ad7`): FAIL. NPS-10 display was not discriminated (mutants M10, M11 survived) and `marcos.sql` listed only mentees over 30 days (MRC-01). The fix was folded into T31 (`879792d`) and T33 (`efd296c`) with autosquash. `git diff 7ab2ad7 063cc95` touches only `src/components/modules/dashboard/dashboard.test.tsx` and `scripts/diagnostico/marcos.sql`. spec.md ACs are unchanged; only the traceability status column changed.

Feature-only range (spec commit onward): `9ce3bdd..063cc95`, 36 commits. Scope: Phases 1–5 (T1–T35). Phase 6 (T36–T39, the engagement indicator) is **out of scope**: it waits on leadership approval and is not a failure. In this project the runtime test tree is `src/**/*.test.ts(x)` (Test Coverage Matrix in tasks.md), so the evidence below cites those files.

**Verdict**: PASS ✅

Both round-1 gaps are closed. M10 and M11 are now killed, and 7 fresh mutations are killed too. `marcos.sql` lists every active `Assinado` mentee and has a `no_indicador` flag. The gate is green.

---

## Task Completion

| Task | Status | Notes |
| ---- | ------ | ----- |
| T1–T35 | ✅ Done | All "Done when" items are checked, except the ones that need production: applying migrations 20261124a–d (T2, T11, T16, T23) and the manual call of `sync-google-calendar` after deploy (T13). Both wait for Lucas's ok, by design (tasks.md "Blast radius") |
| T36–T39 | ⏭️ Out of scope | Phase 6 (engagement) waits for leadership |

---

## Spec-Anchored Acceptance Criteria

| AC | Spec-defined outcome | `file:line` + assertion | Result |
| -- | -------------------- | ----------------------- | ------ |
| SIT-01 | Situação options, in order: Ativo, Pausado, Cancelado, Migrado | `src/components/modules/ficha/aba-cadastro.test.tsx:274` - `expect(prop(ativo,"select",…,"options")).toEqual([ativo,pausado,cancelado,migrado])` | ✅ PASS |
| SIT-02 | "Plano contratado" shown while `migrado` | `src/components/modules/ficha/aba-cadastro.test.tsx:291` - `expect(migrado.vistos.some(id==="ficha-plano_contratado")).toBe(true)` | ✅ PASS |
| SIT-03 | Field hidden for ativo/pausado/cancelado | `src/components/modules/ficha/aba-cadastro.test.tsx:285` - `.toBe(false)` for each of the 3, plus `not.toContain("Plano contratado")` | ✅ PASS |
| SIT-04 | Empty or blank plan → toast "Informe o plano contratado", no write | `src/components/modules/ficha/aba-cadastro.test.tsx:300` - `expect(toastErro.mock.calls).toEqual([["Informe o plano contratado"]])`; `:301` `expect(situacao).not.toHaveBeenCalled()` (both "" and "   ") | ✅ PASS |
| SIT-05 | DB rejects `migrado` with null/blank plan (CHECK) | No runtime evidence (by design; migration not applied). Read: `supabase/migrations/20261124a_situacao_migrado.sql:21` - `check (situacao is distinct from 'migrado' or nullif(btrim(plano_contratado), '') is not null)`, correct | ⚠️ Runtime-unverified (by design) |
| SIT-06 | Stores the trimmed plan; reopening shows `migrado` + text | `src/lib/data/escritas.test.ts:494` - payload `{situacao:"migrado",pausado_em:null,retorno_previsto:null,plano_contratado:"Vitalício"}` from `"  Vitalício "`; `src/components/modules/ficha/aba-cadastro.test.tsx:317` - `.toBe("Anual 2025")` | ✅ PASS |
| SIT-07 | ativo/pausado/cancelado store `plano_contratado = null` | `src/lib/data/escritas.test.ts:502` - `expect(payload.plano_contratado).toBeNull()` (it.each over the 3) | ✅ PASS |
| SIT-08 | Pausado dates unchanged | `src/lib/data/escritas.test.ts:509` - full payload `{situacao:"pausado",pausado_em:"2026-09-01",retorno_previsto:"2026-12-01",plano_contratado:null}` | ✅ PASS |
| SIT-09 | Badge "migrado", name unchanged | `src/components/modules/mentorados/mentorados.test.tsx:172` - `toContain('href="/mentorado/m2">Bruno Dias</a>')`; `:173` `toContain(">migrado</span>")`; `src/components/modules/comum/celulas.test.tsx:10` | ✅ PASS |
| SIT-10 | "Somente migrados" lists exactly the migrados | `src/components/modules/mentorados/mentorados.test.tsx:158` - `expect(ids(ver(filtro({statusFin:"migrados"})))).toEqual(["m2"])`; `src/lib/mentorados.test.ts:87` `toEqual(["m6"])` | ✅ PASS |
| SIT-11 | `migrado` is not active; keeps all rows | `src/lib/mentorados.test.ts:91` - `expect(ehAtivo(migrado)).toBe(false)`; `src/lib/painel.test.ts:324` - `toEqual([1, 3, 3])`. The "keeps rows" half holds by construction (no code deletes on a situação change) | ✅ PASS |
| SIT-12 | Active card shows the migrados count | `src/components/modules/dashboard/dashboard.test.tsx:228` - `toContain("1 pausado(s) · 0 cancelado(s) · 1 migrado(s)")` | ✅ PASS |
| AGD-01 | "Excluir" on each awaiting row, with `excluir` | `src/components/modules/sessoes/sessoes.test.tsx:310` - regex `<button … data-escrita="W05" aria-label="Excluir a sessão …">Excluir</button>` inside the awaiting block | ✅ PASS |
| AGD-02 | No "Excluir" without the capability | `src/components/modules/sessoes/sessoes.test.tsx:314` - `expect(tela(papel).html).not.toContain("Excluir")` for diretoria and mentor (mutant M7 killed) | ✅ PASS |
| AGD-03 | Dialog names mentorado, etapa, date; nothing deleted before confirming | `src/components/modules/sessoes/sessoes.test.tsx:325` - `toContain("Excluir a sessão Diagnóstico de Negócio de Bruno Dias, de 01/04/2026?")`; `:327` `expect(apagar).not.toHaveBeenCalled()` | ✅ PASS |
| AGD-04 | Delete the row and record the event in one transaction | `src/lib/data/escritas.test.ts:199` - `expect(f.pedidos).toEqual([[["rpc","excluir_sessao",{p_id:"s3"}]]])`. The transaction itself is SQL with no runtime test (by design): `supabase/migrations/20261124b_sessoes_descartadas.sql:31-55`, one plpgsql function, `raise exception` rolls back the discard | ✅ PASS (client) · ⚠️ DB half runtime-unverified |
| AGD-05 | Row leaves the block and the counter drops, with no manual reload | `src/components/modules/sessoes/sessoes.test.tsx:338` - `expect(recarregar).toHaveBeenCalledTimes(1)`; `:339` `toEqual([["s3"]])`. The counter is recomputed from the reloaded data; no test asserts "count − 1" on the Dashboard | ✅ PASS (note) |
| AGD-06 | Sync skips a discarded event id | No runtime evidence (by design: Deno, no runner). Read: `supabase/functions/sync-google-calendar/index.ts:244-246,256` - reads the list before the loop, `throw` on error, `if (descartados.has(ev.id)) { descartadas++; continue; }` placed before any insert/update | ⚠️ Runtime-unverified (by design) |
| AGD-07 | The ficha uses the same deletion | `src/lib/data/escritas.test.ts:199` (delSessao → rpc) + `src/components/modules/ficha/aba-sessoes.tsx:68` calls `delSessao` | ✅ PASS |
| AGD-08 | Failure keeps the row, shows the toast, records no discard | `src/components/modules/sessoes/sessoes.test.tsx:354` - `expect(recarregar).not.toHaveBeenCalled()`, row still in the block (`:357`); `src/lib/data/escritas.test.ts:205,209` - error and missing id → `ok:false` (M14 killed). "No discard" is the SQL rollback (read, correct) | ✅ PASS |
| AGD-09 | No other session row changes | `src/lib/data/escritas.test.ts:199` - single rpc with only `p_id`; SQL `delete from sessoes where id = p_id` (`supabase/migrations/20261124b_sessoes_descartadas.sql:48`) | ✅ PASS |
| ACP-01 | Entry rule unchanged | `src/lib/painel.test.ts:138` - `expect(resultado.listas.risco.total).toBe(2)` (pre-existing rule test still green); `:151` same entries plus ref | ✅ PASS |
| ACP-02 | Exactly 5 values, in order | `src/lib/acompanhamento.test.ts:11` - labels `toEqual([...5])`; `src/components/modules/dashboard/dashboard.test.tsx:354` - select `options` toEqual the 5 | ✅ PASS |
| ACP-03 | "Último contato" shows the date or "—" | `src/components/modules/dashboard/dashboard.test.tsx:375` - `toContain("10/11/2026")` and `toContain("—")` | ✅ PASS |
| ACP-04 | No record → "Pendente de contato" and "—" | `src/lib/acompanhamento.test.ts:22` - `toEqual({status:"pendente",ultimoContato:null})` | ✅ PASS |
| ACP-05 | Re-entry with a different reference → Pendente | `src/lib/acompanhamento.test.ts:26`; `src/lib/painel.test.ts:151,167` (M6 killed) | ✅ PASS |
| ACP-06 | Select with `editarMentorado`, text otherwise; date read-only for every role | `src/components/modules/dashboard/dashboard.test.tsx:365` - `toHaveLength(0)` for diretoria and mentor; `:377` `not.toMatch(/<input[^>]*type="date"/)` (M9 killed) | ✅ PASS |
| ACP-07 | "Contato realizado" → today, overwriting; other statuses keep the date | `src/lib/acompanhamento.test.ts:42` - `.toBe("2026-12-02")` over `"2026-11-10"`; `:48-49`; `src/components/modules/dashboard/dashboard.test.tsx:387,397` (M3 killed) | ✅ PASS |
| ACP-08 | Persisted, survives reload: upsert by mentorado | `src/lib/data/escritas.test.ts:792` - full payload `{mentorado_id,referencia,status,ultimo_contato}` + `{onConflict:"mentorado_id"}`; `src/lib/data/leituras.test.ts:283` - loaded back for every role | ✅ PASS |
| ACP-09 | No column of `mentorados`, no row of `sessoes` touched | `src/lib/data/escritas.test.ts:789` - `expect(f.pedidos).toEqual([...one acompanhamento_sem_sessao call])` | ✅ PASS |
| ACP-10 | Keeps the "Contatar" button | `src/components/modules/dashboard/dashboard.test.tsx:331` - wa.me link in the `risco` list | ✅ PASS |
| ACP-11 | Failed write → toast; list shows the persisted value | `src/components/modules/dashboard/dashboard.test.tsx:407` - `toHaveBeenCalledWith("permission denied")`; `:408` `.toBe("sem_resposta")` | ✅ PASS |
| IMP-01 | Read-only diagnostic: Circle errors + non-concluded implementação, split by origin | No runtime test (by design). Read: `scripts/diagnostico/implementacao.sql:25-37` covers (a) `circle_presencas` with `erro` by e-mail/payload, (b) non-concluded split by `circle_event_id`, (c) concluded before fechamento | ⚠️ Runtime-unverified (by design) |
| IMP-02 | Only `select` | Read: `grep -iE '^\s*(insert|update|delete|drop|alter|create|truncate|grant)' scripts/diagnostico/*.sql` → no match | ⚠️ Runtime-unverified (by design) |
| IMP-03 | Report lists divergent mentorados with cause and fix | Read: `docs/planejamento/conferencia-implementacao-marcos.md:9-20` - 44 active, 0 divergent (empty `circle_presencas`, 0 implementação sessions), cause named; CX examples still pending | ⚠️ Runtime-unverified (by design) |
| MRC-01 | Per active `Assinado` mentorado: indicator ref + latest `updated_at` | Read: `scripts/diagnostico/marcos.sql:5-9` - every active (`situacao`, with fallback to the old boolean) with `contrato_status = 'Assinado'`; `:10-15` ref = marco `CONCLUIDO`/`passou` by `data`, else `updated_at`; `:24` else `data_fechamento`; `:16-19` latest `updated_at` of any status. The final `select` (`:30-41`) has no `where`; `:34` `no_indicador` = ref > 30 days (null ref → false, same as `painel.ts:159` `if (!ref) return []`) | ⚠️ Runtime-unverified (by design), deviation fixed |
| MRC-02 | Only `select` | Read: same grep, no match | ⚠️ Runtime-unverified (by design) |
| MRC-03 | Exact hint text | `src/components/modules/dashboard/dashboard.test.tsx:233` - `toContain("Subida é marco concluído. A data é a do marco; sem data, a da última gravação; quem nunca subiu conta do fechamento.")` | ✅ PASS |
| MRC-04 | Report lists marco updated in the last 30 days but still in the indicator | Read: `docs/planejamento/conferencia-implementacao-marcos.md` (Ajuste 05 section) | ⚠️ Runtime-unverified (by design) |
| NPS-01 | Pending rule unchanged | `src/lib/painel.test.ts:255` - `[["n1","pendente_envio",0,null]]` (the session the existing rule selects) | ✅ PASS |
| NPS-02 | wa.me with message: first name, etapa, mentor, link | `src/components/modules/dashboard/dashboard.test.tsx:457` - exact `href="https://wa.me/5511999998888?text=${encodeURIComponent("Oi, Ana! Como foi a sua sessão de Checkup 2 com Luan? … https://forms.gle/T3LXnbaPWt1LL8B47")}"` | ✅ PASS |
| NPS-03 | No number → "Contatar" badge without a link | `src/components/modules/dashboard/dashboard.test.tsx:458` - `toContain(renderToStaticMarkup(<Badge variant="warning">Contatar</Badge>))` | ✅ PASS |
| NPS-04 | "Marcar como enviado" only with `editarMentorado` | `src/components/modules/dashboard/dashboard.test.tsx:465,468` - admin sees it, diretoria `not.toContain` (M8 killed) | ✅ PASS |
| NPS-05 | Records (mentorado, session, today, operator); row leaves list and counter | `src/lib/data/escritas.test.ts:825` - insert `{mentorado_id:"m1",sessao_id:"s1",enviado_em:"2026-12-02"}`; `src/components/modules/dashboard/dashboard.test.tsx:479` - `[["m1","n1",HOJE],["m2","n2",HOJE]]`. Operator = `enviado_por default auth.uid()` (SQL, not run) | ✅ PASS |
| NPS-06 | Days 0 to 9 → out of list and counter | `src/lib/nps.test.ts:245-246` - day 0 and day 9 → `"aguardando"` (M2 killed); `src/lib/painel.test.ts:261` - `toEqual([[], 0, 0])` | ✅ PASS |
| NPS-07 | Day 10+ → "Sem resposta — Recontatar", counted | `src/lib/nps.test.ts:250` - `{estado:"recontatar",tentativas:1,ultimo:"2026-11-20"}` (M1 killed); `src/lib/painel.test.ts:268-269` | ✅ PASS |
| NPS-08 | A response removes the row whatever the attempt age | `src/lib/painel.test.ts:275` - `expect(npsDe(envios,{nps:[resposta]}).itens).toEqual([])` for 10-day, 3-day and no attempt | ✅ PASS |
| NPS-09 | A new attempt restarts the window | `src/lib/nps.test.ts:255` - `{estado:"aguardando",tentativas:2,ultimo:"2026-11-25"}`; `src/lib/data/escritas.test.ts:835` `["insert","insert"]` | ✅ PASS |
| NPS-10 | Append-only; **row shows the attempt count and the latest date** | Append-only: `src/lib/data/escritas.test.ts:825` (insert only; SQL grants only select/insert). Display: `src/components/modules/dashboard/dashboard.test.tsx:446` - `expect(celulas.slice(0, 6)).toEqual(["22/11/2026", "Checkup 1", "Sergio", "Sem resposta — Recontatar", "2", "21/11/2026"])`, with attempts given out of order (21/11, 19/11) and a latest attempt that differs from the session date. M10, M11 and F1 killed | ✅ PASS |
| NPS-11 | No attempt → "Pendente de envio" | `src/components/modules/dashboard/dashboard.test.tsx:441` - `toContain("Pendente de envio")`; `src/lib/nps.test.ts:241` | ✅ PASS |
| NPS-12 | An attempt is bound to one session | `src/lib/nps.test.ts:259` - other session → `pendente_envio` (M13 killed); `src/lib/painel.test.ts:263`; `src/lib/data/esquemas.test.ts:437` (no `sessao_id` → `nps_envios: schema mismatch`) | ✅ PASS |
| ENG-01…ENG-12 | — | Phase 6 is out of scope (waits for leadership) | ⏭️ Out of scope |

**Status**: ✅ All runtime-testable ACs covered. 9 ACs are runtime-unverified by design (SQL/Deno/report: SIT-05, AGD-06, IMP-01–03, MRC-01, MRC-02, MRC-04, plus the DB halves of AGD-04 and AGD-08). They were reviewed by reading and are correct.

### Migrations and edge function, checked by reading against design.md

- `20261124a`: the column is `if not exists`; the CHECK keeps its production name (`mentorados_situacao_check`, T1) and is dropped and recreated with 4 values; `mentorados_plano_migrado` matches the design word for word. The trigger is left alone, which is correct per T1 (it maps `cancelado` by equality). Wrapped in `begin/commit`.
- `20261124b`: the PK on `google_event_id` plus `on conflict do nothing` makes it idempotent. RLS allows select/insert only for admin, and `revoke all` + `grant select, insert` means no update or delete. `excluir_sessao` is `security invoker`, so the `sessoes` RLS still decides. "Not found" and "0 rows deleted" both `raise`, and a single rpc call is one statement, so the discard rolls back (AGD-04/AGD-08). Execute is revoked from `public`/`anon`.
- `20261124c`: CHECK of the 5 keys; select for `authenticated`, insert and update for admin. The upsert (`ON CONFLICT DO UPDATE`) needs select + update, and both are granted.
- `20261124d`: append-only (only select/insert are granted, no update/delete policy). Index `(sessao_id, enviado_em desc)`. Select allowed for admin and diretoria, matching the `doCompleto` load.
- `sync-google-calendar`: uses the service role key (`index.ts:4,189`), so RLS on `sessoes_descartadas` does not block it. The skip comes right after the cancelled filter and before any matching, insert or update. A read error throws (fail-fast). `descartadas` is in the JSON response.

---

## Discrimination Sensor

Round 2. Scratch: `git worktree add --detach` at `063cc95` under the session scratchpad, with `node_modules` symlinked. Each mutation was applied by exact anchor (count = 1), the full vitest suite was run (one process at a time), then the file was restored with `git checkout`. Control run (no mutation): 969/970, the only failure is `src/test/repo.test.ts` (STACK-04), because git does not match the `node_modules` symlink with the `node_modules/` rule. That is a scratch artifact: it is absent on the real tree, which ran 970/970. So a mutant counts as killed only when a test other than STACK-04 fails. Worktree removed and pruned. Real tree `git status --porcelain` before = after (` M .specs/LESSONS.md`, ` M .specs/lessons.json`, `?? .specs/features/ajustes-cx/validation.md`): **match**.

| Mutation | File:line | Description | Killed? |
| -------- | --------- | ----------- | ------- |
| M10 | `src/components/modules/dashboard/dashboard.tsx:459` | "Tentativas" column renders `0` instead of `x.tentativas` | ✅ Killed (`dashboard.test.tsx` NPS-10 test) |
| M11 | `src/components/modules/dashboard/dashboard.tsx:460` | "Último envio" renders the session date (`x.data`) instead of `x.ultimo` | ✅ Killed (`dashboard.test.tsx` NPS-10 test) |
| F1 | `src/lib/nps.ts:202` | latest attempt picks the EARLIEST date (`b < a`) | ✅ Killed (`nps.test.ts` NPS-09/10, `dashboard.test.tsx`) |
| F2 | `src/lib/nps.ts:204` | `tentativas` always `1` | ✅ Killed (`nps.test.ts`, `dashboard.test.tsx`) |
| F3 | `src/lib/acompanhamento.ts:30` | any status other than `pendente` overwrites the contact date with today | ✅ Killed (`acompanhamento.test.ts`, `dashboard.test.tsx` ACP-07) |
| F4 | `src/lib/painel.ts:274` | `migrados` counts every non-`ativo` mentee | ✅ Killed (3 tests: `painel.test.ts` ×2, `dashboard.test.tsx` SIT-12) |
| F5 | `src/lib/mentorados.ts:24` | "Somente migrados" filter keeps every non-`ativo` mentee | ✅ Killed (`mentorados.test.ts`, `mentorados.test.tsx` SIT-10) |
| F6 | `src/components/modules/sessoes/sessoes.tsx:191` | "Excluir" column on every block, not only "Aguardando confirmação" | ✅ Killed (`sessoes.test.tsx` AGD-01/02) |
| F7 | `src/lib/nps.ts:209` (`mensagemNps`) | WhatsApp message uses the full name instead of the first name | ✅ Killed (`nps.test.ts`, `dashboard.test.tsx` NPS-02) |

Round 1 (M1–M15 at `7ab2ad7`): 13/15 killed; the other 13 targets are unchanged by the fix (`git diff 7ab2ad7 063cc95` touches no `src/` code file).

**Sensor depth**: P0-style expanded (data integrity: deletion, append-only log, persisted status)
**Result**: 9/9 killed this round. PASS ✅

---

## Code Quality

| Principle | Status |
| --------- | ------ |
| Minimum code | ✅ (pure helpers in `src/lib`, reuses `useEscrita`, `ConfirmDialog`, `linkWhatsapp`, `conferir`) |
| Surgical changes | ✅ (`scripts/parity/*` and `sondar-rls.test.mjs` only gain the 2 new relations) |
| No scope creep | ✅ (Phase 6 untouched) |
| Matches patterns | ✅ (AD-007 ports, Zod schemas, `console.error("[central-elite3d] …")`) |
| Spec-anchored outcome check | ✅ (NPS-10 display now pinned by exact cell values) |
| Per-layer Coverage Expectation met | ✅ |
| Every test maps to a spec requirement | ✅ |
| Documented guidelines followed: tasks.md Test Coverage Matrix, project `CLAUDE.md` | ✅ |

---

## Edge Cases

- [x] migrado → ativo clears the plan and counts as active again: SIT-07 test (`escritas.test.ts:502`) + `ehAtivo`
- [x] Deleting a session with no `google_event_id` records no discard: SQL `if v_sessao.google_event_id is not null` (read)
- [x] Event moved or renamed is still skipped: the sync keys on `ev.id` (read)
- [x] Two operators: last write wins (upsert `onConflict: "mentorado_id"`, `escritas.test.ts:792`)
- [x] An http(s) link in the WhatsApp field opens without text: `src/lib/links.test.ts:67`
- [x] Exactly 9 days stays hidden, exactly 10 returns: `src/lib/nps.test.ts:246,250` (M1/M2 killed)

---

## Gate Check

- **Gate command**: `pnpm typecheck && pnpm test && pnpm build` (Build gate from tasks.md), run on the real tree at `063cc95`; output read from the log, exit code 0
- **Result**: 970 passed, 0 failed, 0 skipped (95 files); `tsc --noEmit` clean; `next build` OK (17/17 static pages)
- **Test count before feature**: 895 (measured in round 1 at `9ce3bdd`)
- **Test count after feature**: 970 (the fix strengthened an existing test; no test added or removed)
- **Delta**: +75 new tests
- **Skipped tests**: none
- **Failures**: none

---

## Fix Plans

None. Round-1 Fix 1 (NPS-10 display) and Fix 2 (MRC-01 scope) are done and verified above.

---

## Requirement Traceability Update

| Requirement | Previous Status | New Status | Runtime evidence |
| ----------- | --------------- | ---------- | ---------------- |
| SIT-01…04, SIT-06…12 | Done | ✅ Verified | see the AC table |
| SIT-05 | Pending | ⏳ Awaiting migration apply | none (SQL, by design) |
| AGD-01…05, AGD-07…09 | Done | ✅ Verified | see the AC table |
| AGD-06 | Done | ⏳ Awaiting deploy + manual invocation | none (Deno, by design) |
| ACP-01…11 | Done | ✅ Verified | see the AC table |
| IMP-01…03, MRC-01, MRC-02, MRC-04 | Done | ✅ Reviewed by reading | none (SQL/report, by design) |
| MRC-03 | Done | ✅ Verified | `dashboard.test.tsx:233` |
| NPS-01…12 | Done | ✅ Verified | see the AC table |
| ENG-01…12 | Pending | ⏭️ Out of scope (Phase 6) | — |

---

## Summary

**Overall**: ✅ Ready (Phases 1–5)

**Spec-anchored check**: 42/42 runtime-testable ACs matched the spec outcome. 9 SQL/Deno/report ACs were reviewed by reading. No spec-precision gaps.
**Sensor**: 9/9 mutations killed this round (M10, M11 + F1–F7)
**Gate**: 970 passed, 0 failed; typecheck and build OK

**What works**: Migrado with the plan (UI + write + filter + badge + count); transactional deletion through the rpc on both screens, plus the sync skip; acompanhamento keyed by referência with the "Contato realizado" date rule and role gating; the NPS send/resend window with exact 9/10-day boundaries, binding per session, the wa.me message, and the attempt count and latest-date columns.

**Issues found**: none blocking. Observation kept from round 1: AGD-05 has no test that asserts "count − 1" on the Dashboard; it holds by construction (the counter is recomputed from the reloaded data).

**Next steps**: apply migrations 20261124a–d, deploy `sync-google-calendar` and invoke it once, after Lucas's ok (intentional, not a failure). Phase 6 (ENG) waits for leadership.
