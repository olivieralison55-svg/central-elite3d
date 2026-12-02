# Ajustes do CX na Central de Controle (7 ajustes) — Specification

**Scope:** Large · **Date:** 2026-11-24 · **Base:** `main@90c8cf3`
**Insumo:** `Central Controle - Ajustes.md`, documento do time de CX (Ajustes 01 a 07), lido em 24/11/2026.
**Status:** Draft. Spec, design e tasks escritos de uma vez, a pedido do Lucas; nada implementado.
**Respostas do CX:** comentários do Google Doc respondidos em 24/11/2026, incorporados em 02/12/2026 (coluna *Confirmed?*).

## Problem Statement

O CX acompanha os mentorados do Elite 3D pela Central, e quatro rotinas acontecem fora dela. Mentorado
migrado para outro produto vira "[migrado]" escrito no nome. Agendamento que não é sessão com mentor
não sai da fila "Aguardando confirmação": a exclusão apaga a linha e o sync do Google a recria na
rodada seguinte. Quem foi contatado na lista "sem sessão há +30 dias" não fica registrado. A
pesquisa de satisfação (NPS) não tem registro de envio nem de reenvio. O time também desconfia
de dois indicadores (implementação e marcos) e quer um indicador de engajamento.

## Goals

- [ ] Zero mentorados identificados como migrados pelo nome: a situação `migrado` com o plano contratado substitui o "[migrado]".
- [ ] Agendamento excluído não volta: 0 recriações pelo sync depois da exclusão.
- [ ] Cada mentorado das listas "sem sessão há +30 dias" e "pesquisa de satisfação pendente" mostra o que o CX já fez e quando.
- [ ] Os indicadores de implementação e de marcos têm a divergência explicada por mentorado, com a causa nomeada.
- [ ] O Dashboard mostra a distribuição de engajamento dos ativos nas 4 faixas do documento.

## Out of Scope

| Feature | Reason |
| ------- | ------ |
| Renomear em massa os mentorados que têm "[migrado]" no nome | Dado de produção editado por script; o CX troca a situação na ficha e tira o sufixo do nome. A spec só deixa de exigir o sufixo |
| Excluir sessão concluída pela tela Sessões | O documento pede a exclusão na fila "Aguardando confirmação"; a ficha continua excluindo qualquer sessão, como hoje |
| Mudar a regra de entrada e saída de "sem sessão há +30 dias" | O documento manda manter a regra atual (Ajuste 03, regra 1 e 8) |
| Corrigir as divergências de implementação e de marcos | Ajustes 04 e 05 pedem conferência. A correção depende da causa achada e entra como emenda desta spec |
| Enviar o WhatsApp automaticamente | O botão abre a conversa já escrita; quem envia é o CX (AD-012) |
| Configurar os pesos e as faixas do engajamento pela tela | Ficam como constantes no código até a liderança fechar os valores |
| Histórico de engajamento ao longo do tempo (série) | O documento pede o percentual atual e a consulta individual |

---

## Assumptions & Open Questions

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --------------------- | -------------- | --------- | ---------- |
| Quem escreve o acompanhamento (Ajuste 03) e o envio do NPS (Ajuste 06) | Quem tem a capacidade `editarMentorado` (hoje só `admin`, o papel do CX). Diretoria e mentor veem e não editam | `papeis.ts`: o CX usa `admin`, e a diretoria não tem escrita em lugar nenhum | y (CX, opção A) |
| Quais agendamentos podem ser excluídos na tela Sessões (Ajuste 02) | As sessões 1:1 com status `Aguardando confirmação`, por quem tem `excluir` | É a fila que o documento cita; o resto continua sendo excluído pela ficha | parcial: o CX confirmou que a exclusão de hoje não funciona e quer alinhar o desenho da tela. A correção do sync (AGD-04, AGD-06, AGD-07) vale para qualquer desenho; AGD-01 a AGD-03 seguem o padrão até a conversa |
| Por que a exclusão "não remove" (Ajuste 02) | O `delete` funciona; o `sync-google-calendar` acha o evento sem sessão (o `google_event_id` saiu com a linha) e cria outra | Lido em `supabase/functions/sync-google-calendar/index.ts:278-353`. A correção é guardar o evento descartado e o sync pular esse evento | y (código) |
| Status do acompanhamento quando o mentorado sai e volta ao indicador | Volta como "Pendente de contato" | Regra 2 do Ajuste 03: entrar no indicador dá "Pendente de contato". Cada entrada é medida pela data de referência (última 1:1 concluída, ou o fechamento) | y (CX) |
| Data do "Último contato" ao mudar o status | Automática e sem edição manual: escolher "Contato realizado" grava hoje, inclusive por cima de uma data anterior (novo contato = nova confirmação do CX). Os outros status não mexem na data | Resposta do CX: "preenchida automaticamente quando o CX alterar o status para Contato realizado; num novo contato, atualizada mediante nova confirmação" | y (CX, mudou o padrão) |
| Link e texto da mensagem do NPS (Ajuste 06) | Constante `LINK_PESQUISA_SESSAO` com o link do formulário da sessão, mais o texto "Oi, {primeiro nome}! Como foi a sua sessão de {etapa} com {mentor}? Responder leva 1 minuto: {link}" | O CX mandou o link `https://forms.gle/T3LXnbaPWt1LL8B47` e aprovou o texto | y (CX) |
| Vínculo da resposta do NPS com a sessão (Ajuste 06, regra 9) | Resposta do mentorado com `respondido_em` no dia da sessão ou depois, como hoje | `nps_respostas` não tem `sessao_id`; a regra atual (`painel.ts:151`) é o vínculo disponível | sem resposta: segue a opção A (padrão anunciado no doc) |
| Contagem dos 10 dias do NPS | Dia 0 é o envio. Do dia 0 ao dia 9 a pendência fica fora; no dia 10 volta como "Sem resposta — Recontatar" | "10 dias corridos a partir da confirmação" lido de forma inclusiva no fim | aberto: o CX pediu para alinhar a contagem numa conversa. Segue o padrão; mudar o prazo é trocar `PRAZO_REENVIO_NPS_DIAS` |
| Pesos e faixas do engajamento (Ajuste 07) | Pesos 40/25/20/15 e faixas 75/50/25 do documento, em constantes | O documento marca os valores como sugestão a validar com Victor e Murilo | n: **liderança** |
| Fórmula de cada critério do engajamento | 1:1: concluídas ÷ meses inteiros da janela. Implementação e plantão: presenças ÷ encontros realizados na janela. Marcos: meses com faturamento registrado ÷ meses da janela. Cada critério para em 100% | "Uma sessão por mês" (regra 4) e "não penalizar atividade não disponível" (regra 7): o denominador conta só o que aconteceu de fato | n: **liderança** |
| Critério sem denominador (janela menor que 30 dias, nenhum encontro realizado) | Sai do cálculo e os pesos dos outros se redistribuem. Sem nenhum critério: "Sem dados suficientes", fora das 4 faixas | Regra 7 e ponto pendente 5 do documento | n |
| Janela do engajamento | Padrão 90 dias, com filtro 30/60/90; começa no maior entre (hoje − N + 1) e o fechamento | Regra 3 e "filtro por período" do documento | n |
| O que tira da lista "Sem subir de marco há +30 dias" (Ajuste 05) | Só marco concluído (opção A, regra de hoje); a tela explica a regra (MRC-03) | Sem resposta no doc; é a regra em produção | sem resposta: padrão |
| Presença em implementação pelo Google Meet (Ajuste 04) | Encontro do Meet é lançado à mão na Central e só conta quando está `Concluída`; o diagnóstico separa esses lançamentos (IMP-01) | O CX contou que parte das implementações acontece no Meet, fora do Circle, e vai mandar exemplos | y (CX; exemplos pendentes) |
| Ajustes 04 e 05 entregam conferência | Um script SQL só de leitura por ajuste, mais um relatório com cada divergência e a causa | O documento pede "conferir e documentar"; a correção depende do que aparecer | y (documento) |

**Open questions:** none bloqueante fora da Fase 6. Seguem abertas no doc: a aprovação da liderança (engajamento, Fase 6 só depois dela), a contagem dos 10 dias e o desenho da exclusão (conversa pedida pelo CX, padrão até lá) e os exemplos de implementação (o relatório IMP-03 espera por eles).

---

## User Stories

### P1: Situação "Migrado" com plano contratado ⭐ MVP (Ajuste 01)

**User Story**: Como CX, quero marcar o mentorado como Migrado e informar o plano para onde ele foi, sem mexer no nome dele.

**Why P1**: Hoje a informação mora no nome, o que suja busca, relatório e e-mail.

**Acceptance Criteria**:

1. The ficha (aba Cadastro) SHALL list four situations in the Situação select, in this order: Ativo, Pausado, Cancelado, Migrado. `[SIT-01]`
2. WHILE the selected situação is `migrado` the ficha SHALL show the free-text field "Plano contratado" next to the select. `[SIT-02]`
3. WHILE the selected situação is `ativo`, `pausado` or `cancelado` the ficha SHALL hide "Plano contratado". `[SIT-03]`
4. IF the operator saves `migrado` with "Plano contratado" empty or whitespace-only THEN the ficha SHALL refuse to save and show "Informe o plano contratado". `[SIT-04]`
5. IF a write reaches the database with `situacao = 'migrado'` and a null or blank `plano_contratado` THEN the database SHALL reject it with a CHECK violation. `[SIT-05]`
6. WHEN the operator saves `migrado` with a plan THEN the system SHALL store the trimmed plan text, and reopening the ficha SHALL show `migrado` and that text. `[SIT-06]`
7. WHEN the operator saves `ativo`, `pausado` or `cancelado` THEN the system SHALL store `plano_contratado` as null. `[SIT-07]`
8. WHEN the operator saves `pausado` THEN the system SHALL keep the current "Pausado em" and "Retorno previsto" behavior unchanged. `[SIT-08]`
9. The Mentorados list SHALL show the badge "migrado" next to the name of a migrated mentorado, with the name unchanged. `[SIT-09]`
10. The Mentorados filter SHALL offer "Somente migrados", which lists exactly the mentorados whose situação is `migrado`. `[SIT-10]`
11. The system SHALL treat `migrado` as not active: a migrated mentorado SHALL NOT count in any indicator that counts active mentorados (`ehAtivo`) and SHALL keep every session, parcela, marco and faturamento row. `[SIT-11]`
12. The Dashboard "Mentorados ativos" card SHALL show the count of migrados next to pausados and cancelados. `[SIT-12]`

**Independent Test**: marcar um mentorado de teste como Migrado com "Vitalício", recarregar, ver o selo na lista e o filtro trazendo só ele.

---

### P1: Exclusão definitiva de agendamento ⭐ MVP (Ajuste 02)

**User Story**: Como CX, quero excluir da fila "Aguardando confirmação" um agendamento que não é sessão com mentor, e que ele não volte.

**Why P1**: Prioridade alta no documento; o agendamento errado infla a contagem de pendentes.

**Acceptance Criteria**:

1. WHERE the operator has the capability `excluir` the Sessões screen SHALL show an "Excluir" action on the rows of the "Aguardando confirmação" block (1:1 sessions with status `Aguardando confirmação`, one action per row). `[AGD-01]`
2. WHERE the operator lacks the capability `excluir` the Sessões screen SHALL NOT show the "Excluir" action. `[AGD-02]`
3. WHEN the operator clicks "Excluir" THEN the system SHALL open a confirmation dialog naming the mentorado, the etapa and the date, and SHALL delete nothing until the operator confirms. `[AGD-03]`
4. WHEN the operator confirms THEN the system SHALL delete the session row and, if it has a `google_event_id`, record that event id as discarded, in a single transaction. `[AGD-04]`
5. WHEN the deletion succeeds THEN the row SHALL leave the "Aguardando confirmação" block and the Dashboard item "Sessões aguardando confirmação" SHALL show the count minus one, without a manual reload. `[AGD-05]`
6. WHEN `sync-google-calendar` reads an event whose id is recorded as discarded THEN the sync SHALL skip it and create or update no session row. `[AGD-06]`
7. The ficha's session deletion SHALL use the same transactional deletion as AGD-04, so a session deleted from the ficha does not come back either. `[AGD-07]`
8. IF the deletion fails (RLS refusal, 0 rows, network) THEN the system SHALL keep the row, show the error toast, and record no discarded event. `[AGD-08]`
9. The deletion SHALL change no other session row: concluded, scheduled and other awaiting sessions keep their data. `[AGD-09]`

**Independent Test**: excluir uma linha de "Aguardando confirmação" cujo evento ainda existe no Google, rodar o sync e conferir que a linha não volta e o contador caiu 1.

---

### P1: Status de acompanhamento em "sem sessão há +30 dias" ⭐ MVP (Ajuste 03)

**User Story**: Como CX, quero registrar em que pé está o contato com cada mentorado parado, para não contatar duas vezes nem esquecer ninguém.

**Why P1**: É a lista que o CX trabalha todo dia.

**Acceptance Criteria**:

1. The list "Mentorados sem sessão há +30 dias" SHALL keep the current entry rule (`semSessao30` in `src/lib/painel.ts`). `[ACP-01]`
2. The list SHALL show a column "Status do acompanhamento" with exactly five values: Pendente de contato, Contato realizado, Sem resposta, Aguardando agendamento, Agendado. `[ACP-02]`
3. The list SHALL show a column "Último contato" with the recorded date, or "—" when none. `[ACP-03]`
4. WHEN a mentorado enters the indicator with no record for the current entry THEN the system SHALL show "Pendente de contato" and "—". `[ACP-04]`
5. WHEN a mentorado leaves the indicator and later enters it again with a different reference date THEN the system SHALL show "Pendente de contato" again, ignoring the previous entry's record. `[ACP-05]`
6. WHERE the operator has `editarMentorado` the status SHALL be an editable select; WHERE the operator lacks it the status SHALL be read-only text. The "Último contato" date SHALL be read-only for every role. `[ACP-06]`
7. WHEN the operator sets the status to "Contato realizado" THEN the system SHALL record today (`hojeSP()`) as the last contact, replacing any previous date; WHEN the operator sets any other status THEN the system SHALL keep the recorded date. `[ACP-07]`
8. WHEN the operator changes the status or the date THEN the system SHALL persist it, and the value SHALL survive a page reload and a logout. `[ACP-08]`
9. The acompanhamento write SHALL change no column of `mentorados` and no row of `sessoes`. `[ACP-09]`
10. The list SHALL keep the existing "Contatar" WhatsApp button. `[ACP-10]`
11. IF the write fails THEN the system SHALL show the error toast and the list SHALL show the last persisted value. `[ACP-11]`

**Independent Test**: num mentorado da lista, escolher "Contato realizado", recarregar e ver o status e a data de hoje; escolher "Sem resposta" e ver a data mantida.

---

### P2: Conferência do indicador de implementação (Ajuste 04)

**User Story**: Como CX, quero saber por que mentorados com presença em implementação aparecem em "Sem sessão de implementação".

**Why P2**: É verificação; a correção depende da causa.

**Acceptance Criteria**:

1. The repository SHALL contain a read-only SQL diagnostic that lists, for each active mentorado in "Sem sessão de implementação", the matching evidence of attendance found anywhere: rows of `circle_presencas` with `erro` not null whose e-mail or payload matches the mentorado, and `sessoes` rows of etapa "Sessão de Implementação Mensal" with a status other than `Concluída`, split by origin (Circle webhook vs. entered by hand, which covers the Google Meet encounters). `[IMP-01]`
2. The diagnostic SHALL contain only `select` statements. `[IMP-02]`
3. WHEN the diagnostic has run against production THEN `docs/planejamento/conferencia-implementacao-marcos.md` SHALL list the divergent mentorados (first name and initial), with the cause found and the proposed fix per mentorado. `[IMP-03]`

**Independent Test**: rodar o SQL no editor do Supabase e cruzar com a lista do Dashboard.

---

### P2: Conferência do indicador de marcos (Ajuste 05)

**User Story**: Como CX, quero entender por que mentorados com marco atualizado continuam em "Sem subir de marco há +30 dias".

**Why P2**: Mesma razão do Ajuste 04.

**Acceptance Criteria**:

1. The repository SHALL contain a read-only SQL diagnostic that lists, for each active mentorado with contract `Assinado`, the reference date the indicator uses (`data` of the latest marco `CONCLUIDO`/`passou`, else its `updated_at`, else `data_fechamento`) and the latest `mentorado_marcos.updated_at` of any status. `[MRC-01]`
2. The diagnostic SHALL contain only `select` statements. `[MRC-02]`
3. The list's hint (`dica`) SHALL state the rule in use: "Subida é marco concluído. A data é a do marco; sem data, a da última gravação; quem nunca subiu conta do fechamento." `[MRC-03]`
4. WHEN the diagnostic has run against production THEN the same report as IMP-03 SHALL list the mentorados whose marco was updated in the last 30 days and still appear in the indicator, with the cause per mentorado. `[MRC-04]`

**Independent Test**: rodar o SQL e conferir que cada mentorado que o CX citou aparece com a causa.

---

### P1: Envio e reenvio do NPS ⭐ MVP (Ajuste 06)

**User Story**: Como CX, quero mandar a pesquisa pelo WhatsApp, marcar que mandei, e só ver o mentorado de novo se ele não responder em 10 dias.

**Why P1**: Sem o registro, o CX reenvia a quem já recebeu e esquece quem não respondeu.

**Acceptance Criteria**:

1. The list "Pesquisa de satisfação pendente" SHALL keep the current pending rule (the latest 1:1 concluded since `INICIO_COBRANCA_NPS`, at least `PRAZO_RESPOSTA_DIAS` days ago, with no response from the session day on). `[NPS-01]`
2. The list SHALL show a "Contatar" button that opens `https://wa.me/<número>?text=<mensagem>` with the standard message, which contains the mentorado's first name, the session etapa, the mentor and `LINK_PESQUISA_SESSAO`. `[NPS-02]`
3. IF the mentorado has no recognizable WhatsApp number (`linkWhatsapp` returns null) THEN the list SHALL show the badge "Contatar" without a link, as the +30 list does. `[NPS-03]`
4. WHERE the operator has `editarMentorado` the list SHALL show "Marcar como enviado" on the row of the pending mentorado. `[NPS-04]`
5. WHEN the operator clicks "Marcar como enviado" THEN the system SHALL record a send attempt (mentorado, session, date = today, operator) and remove the row from the list and from the counter. `[NPS-05]`
6. WHILE the latest attempt for that session is between 0 and 9 days old (inclusive) and no response exists THEN the system SHALL keep the row out of the list and out of the counter. `[NPS-06]`
7. WHEN the latest attempt is 10 or more days old and no response exists THEN the system SHALL show the row again with the status "Sem resposta — Recontatar" and count it. `[NPS-07]`
8. WHEN a response linked to that session arrives (NPS-01 rule) THEN the system SHALL remove the row from the list and the counter, whatever the attempt age. `[NPS-08]`
9. WHEN the operator marks a "Sem resposta — Recontatar" row as sent THEN the system SHALL record a new attempt and restart the 10-day window from it. `[NPS-09]`
10. The system SHALL keep the attempts append-only (no update, no delete), and the row SHALL show the number of attempts and the date of the latest. `[NPS-10]`
11. WHILE a row has no attempt the system SHALL show the status "Pendente de envio". `[NPS-11]`
12. The system SHALL bind a send attempt to exactly one session (`sessao_id`): an attempt for an older session SHALL NOT hide the row of a newer session. `[NPS-12]`

**Independent Test**: marcar como enviado, ver a linha sumir; simular o envio com data de 10 dias atrás e ver a linha voltar com "Sem resposta — Recontatar".

---

### P3: Indicador de engajamento (Ajuste 07)

**User Story**: Como liderança e CX, quero ver o engajamento de cada ativo e a distribuição por faixa, para agir antes do desengajamento.

**Why P3**: Proposta pendente de validação com a liderança (documento, status do Ajuste 07).

**Acceptance Criteria**:

1. The engagement calculation SHALL include only mentorados whose situação is `ativo`; `pausado`, `cancelado` and `migrado` SHALL be excluded from the distribution and from the list. `[ENG-01]`
2. The window SHALL span at least 1 day and at most N days: from the later of (today − N + 1 days) and `data_fechamento`, up to today, with N ∈ {30, 60, 90} chosen in a filter, default 90. `[ENG-02]`
3. The 1:1 criterion SHALL be min(1, concluded 1:1 sessions in the window ÷ floor(window days ÷ 30)), and SHALL be not applicable when floor(window days ÷ 30) = 0. `[ENG-03]`
4. The implementação criterion SHALL be min(1, mentorado's concluded implementação rows in the window ÷ distinct implementação encounters held in the window), not applicable when no encounter was held. `[ENG-04]`
5. The plantão criterion SHALL be min(1, mentorado's concluded plantão rows in the window ÷ distinct plantão encounters held in the window), not applicable when no encounter was held. `[ENG-05]`
6. The marcos criterion SHALL be min(1, distinct months in the window with a `faturamento_mensal` row for the mentorado ÷ months fully inside the window), not applicable when no month is fully inside it. `[ENG-06]`
7. The score SHALL be the weighted mean of the applicable criteria with the weights 0.40 (1:1), 0.25 (implementação), 0.20 (plantão), 0.15 (marcos), renormalized over the applicable ones, as an integer percentage 0–100 (rounded half up). `[ENG-07]`
8. The system SHALL classify a score of 75–100 as "Alto", 50–74 as "Moderado", 25–49 as "Baixo" and 0–24 as "Muito baixo". `[ENG-08]`
9. IF no criterion is applicable THEN the system SHALL classify the mentorado as "Sem dados suficientes" and count it outside the four bands. `[ENG-09]`
10. The Dashboard SHALL show a section "Engajamento" with a bar chart of the count per band, the count of "Sem dados suficientes", and the list of active mentorados sorted by score ascending. `[ENG-10]`
11. WHEN the operator opens a mentorado's row THEN the system SHALL show the four criteria (1:1, implementação, plantão, marcos) with value, weight and applicability. `[ENG-11]`
12. The calculation SHALL run on the loaded dataset at render time, so a new session, presence or faturamento row changes the result on the next data load. `[ENG-12]`

**Independent Test**: com o dataset de fixtures, conferir o percentual de 3 mentorados calculados à mão e a contagem por faixa.

---

## Edge Cases

- IF a mentorado `migrado` is set back to `ativo` THEN the system SHALL clear `plano_contratado` and count it as active again (SIT-07, SIT-11).
- IF the session being deleted has no `google_event_id` (created by hand or by the Circle) THEN the system SHALL delete it and record no discarded event (AGD-04).
- IF the operator deletes a session whose Google event was later moved or renamed THEN the sync SHALL still skip it, because the event id does not change (AGD-06).
- IF two operators change the acompanhamento of the same mentorado THEN the last write SHALL win (upsert by mentorado), with no error (ACP-08).
- IF the mentorado's WhatsApp field holds an http(s) link instead of a number THEN "Contatar" SHALL open that link without the message (NPS-02, AD-012).
- WHEN the latest attempt is exactly 9 days old THEN the row SHALL stay hidden; WHEN it is exactly 10 days old THEN it SHALL return (NPS-06, NPS-07).
- WHEN a mentorado joined 20 days ago with no encounter held THEN the engagement SHALL be "Sem dados suficientes" (ENG-09).
- IF a mentorado attended more encounters than were held (duplicate presence) THEN the criterion SHALL stop at 100% (ENG-04, ENG-05).

---

## Implicit-Requirement Dimensions

| Dimension | Coverage |
| --------- | -------- |
| Input validation & bounds | SIT-04, SIT-05 (plano obrigatório), ACP-02 (5 valores, CHECK no banco), NPS-06/07 (limites 9 e 10 dias), ENG-02 (N ∈ {30,60,90}) |
| Failure / partial-failure states | AGD-04 e AGD-08 (uma transação: sem evento descartado órfão), ACP-11 |
| Idempotency / retry / duplicate handling | ACP-08 (upsert por mentorado), AGD-04 (evento descartado com chave primária: descartar de novo não duplica), NPS-10 (cada clique é uma tentativa, por desenho) |
| Auth boundaries & rate limits | AGD-01/02, ACP-06, NPS-04 na tela; RLS nas tabelas novas com a mesma regra (design). Rate limit N/A: app interno de ~5 usuários |
| Concurrency / ordering | Último a gravar vence no acompanhamento; sync x exclusão: a exclusão grava o evento descartado na mesma transação, e o sync lê a lista antes do laço (design, risco R3) |
| Data lifecycle / expiry | Evento descartado e tentativas de NPS ficam para sempre (volume de dezenas por mês). Excluir o mentorado leva junto (ON DELETE CASCADE) |
| Observability | Erros de escrita no `console.error("[central-elite3d] …")`, como o resto; o sync conta `descartadas` na resposta JSON |
| External-dependency failure | WhatsApp: só um link. Google Calendar: o sync já trata falha; a lista de descartados é uma consulta antes do laço e, se falhar, a função para com erro (fail-fast) em vez de recriar |
| State-transition integrity | Situação: qualquer → qualquer, com o plano obrigatório só em `migrado` (SIT-04/05/07). Acompanhamento: qualquer status → qualquer status. NPS: Pendente de envio → enviado (fora) → Sem resposta — Recontatar → enviado (fora); resposta encerra em qualquer ponto |

---

## Requirement Traceability

| Requirement ID | Story | Phase | Status |
| -------------- | ----- | ----- | ------ |
| SIT-01 | P1: Migrado | Tasks | Pending |
| SIT-02 | P1: Migrado | Tasks | Pending |
| SIT-03 | P1: Migrado | Tasks | Pending |
| SIT-04 | P1: Migrado | Tasks | Pending |
| SIT-05 | P1: Migrado | Tasks | Pending |
| SIT-06 | P1: Migrado | Tasks | Pending |
| SIT-07 | P1: Migrado | Tasks | Pending |
| SIT-08 | P1: Migrado | Tasks | Pending |
| SIT-09 | P1: Migrado | Tasks | Pending |
| SIT-10 | P1: Migrado | Tasks | Pending |
| SIT-11 | P1: Migrado | Tasks | Pending |
| SIT-12 | P1: Migrado | Tasks | Pending |
| AGD-01 | P1: Exclusão | Tasks | Pending |
| AGD-02 | P1: Exclusão | Tasks | Pending |
| AGD-03 | P1: Exclusão | Tasks | Pending |
| AGD-04 | P1: Exclusão | Tasks | Pending |
| AGD-05 | P1: Exclusão | Tasks | Pending |
| AGD-06 | P1: Exclusão | Tasks | Pending |
| AGD-07 | P1: Exclusão | Tasks | Pending |
| AGD-08 | P1: Exclusão | Tasks | Pending |
| AGD-09 | P1: Exclusão | Tasks | Pending |
| ACP-01 | P1: Acompanhamento | Tasks | Pending |
| ACP-02 | P1: Acompanhamento | Tasks | Pending |
| ACP-03 | P1: Acompanhamento | Tasks | Pending |
| ACP-04 | P1: Acompanhamento | Tasks | Pending |
| ACP-05 | P1: Acompanhamento | Tasks | Pending |
| ACP-06 | P1: Acompanhamento | Tasks | Pending |
| ACP-07 | P1: Acompanhamento | Tasks | Pending |
| ACP-08 | P1: Acompanhamento | Tasks | Pending |
| ACP-09 | P1: Acompanhamento | Tasks | Pending |
| ACP-10 | P1: Acompanhamento | Tasks | Pending |
| ACP-11 | P1: Acompanhamento | Tasks | Pending |
| IMP-01 | P2: Implementação | Tasks | Pending |
| IMP-02 | P2: Implementação | Tasks | Pending |
| IMP-03 | P2: Implementação | Tasks | Pending |
| MRC-01 | P2: Marcos | Tasks | Pending |
| MRC-02 | P2: Marcos | Tasks | Pending |
| MRC-03 | P2: Marcos | Tasks | Pending |
| MRC-04 | P2: Marcos | Tasks | Pending |
| NPS-01 | P1: NPS | Tasks | Pending |
| NPS-02 | P1: NPS | Tasks | Pending |
| NPS-03 | P1: NPS | Tasks | Pending |
| NPS-04 | P1: NPS | Tasks | Pending |
| NPS-05 | P1: NPS | Tasks | Pending |
| NPS-06 | P1: NPS | Tasks | Pending |
| NPS-07 | P1: NPS | Tasks | Pending |
| NPS-08 | P1: NPS | Tasks | Pending |
| NPS-09 | P1: NPS | Tasks | Pending |
| NPS-10 | P1: NPS | Tasks | Pending |
| NPS-11 | P1: NPS | Tasks | Pending |
| NPS-12 | P1: NPS | Tasks | Pending |
| ENG-01 | P3: Engajamento | Tasks | Pending |
| ENG-02 | P3: Engajamento | Tasks | Pending |
| ENG-03 | P3: Engajamento | Tasks | Pending |
| ENG-04 | P3: Engajamento | Tasks | Pending |
| ENG-05 | P3: Engajamento | Tasks | Pending |
| ENG-06 | P3: Engajamento | Tasks | Pending |
| ENG-07 | P3: Engajamento | Tasks | Pending |
| ENG-08 | P3: Engajamento | Tasks | Pending |
| ENG-09 | P3: Engajamento | Tasks | Pending |
| ENG-10 | P3: Engajamento | Tasks | Pending |
| ENG-11 | P3: Engajamento | Tasks | Pending |
| ENG-12 | P3: Engajamento | Tasks | Pending |

**Coverage:** 63 total, 63 mapped to tasks, 0 unmapped.

---

## Success Criteria

- [ ] Nenhum mentorado com "[migrado]" no nome 30 dias depois do deploy (o CX migrou a situação).
- [ ] 0 sessões recriadas pelo sync para eventos excluídos (contador `descartadas` da resposta do sync > 0 e nenhuma linha nova com aquele `google_event_id`).
- [ ] 100% dos mentorados da lista +30 com status diferente de "Pendente de contato" em até 7 dias da entrada.
- [ ] O relatório de conferência nomeia a causa de cada divergência dos Ajustes 04 e 05.
