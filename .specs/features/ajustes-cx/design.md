# Ajustes do CX — Design

**Spec**: `.specs/features/ajustes-cx/spec.md`
**Status**: Draft

O padrão da casa fica como está (AD-007): o browser lê o banco, `src/lib/` tem as regras como
funções puras, `src/lib/data/escritas.ts` tem as escritas, e o RLS recusa. Os sete ajustes viram
4 migrations, 3 módulos puros novos e mudanças em 4 telas. Nenhuma dependência nova.

---

## Architecture Overview

```mermaid
graph TD
  subgraph Banco[Supabase]
    M[mentorados + plano_contratado]
    S[sessoes]
    SD[sessoes_descartadas]
    AS[acompanhamento_sem_sessao]
    NE[nps_envios]
    RPC[excluir_sessao rpc]
  end
  SYNC[sync-google-calendar] -- pula evento descartado --> SD
  SYNC --> S
  RPC --> S
  RPC --> SD
  L[leituras.carregarTudo] --> M & S & AS & NE
  L --> P[painel.ts]
  P --> ACP[acompanhamento.ts]
  P --> NPSE[nps.ts estadoEnvio]
  P --> ENG[engajamento.ts]
  P --> D[dashboard.tsx]
  F[ficha aba-cadastro] -- salvarSituacao --> M
  SES[sessoes.tsx Excluir] -- delSessao --> RPC
  FS[ficha aba-sessoes] -- delSessao --> RPC
  D -- salvarAcompanhamento --> AS
  D -- registrarEnvioNps --> NE
```

### Abordagem do Ajuste 02 (a única com alternativa real)

| Opção | Como | Veredito |
| ----- | ---- | -------- |
| **A. Evento descartado (recomendada)** | Tabela `sessoes_descartadas(google_event_id)`; a rpc `excluir_sessao` apaga a linha e grava o evento na mesma transação; o sync pula o evento | Uma tabela e uma consulta no sync. Nenhuma leitura muda |
| B. Exclusão lógica | Coluna `descartada` em `sessoes` | Toda leitura e contador de sessão passaria a filtrar (painel, matriz, sessões, ficha, faturamento dos mentores): um esquecido recoloca a sessão no número |
| C. Apagar o evento no Google | O sync ou a tela chama a API de Calendar | Escrita externa e destrutiva: o evento é da agenda do CX ou do mentor e pode servir a outra coisa |

---

## Code Reuse Analysis

### Existing Components to Leverage

| Component | Location | How to Use |
| --------- | -------- | ---------- |
| `situacaoDe` / `ehAtivo` | `src/lib/mentorados.ts:9-12` | `migrado` entra como mais um valor; `ehAtivo` já o exclui sem mudança |
| `FILTROS` | `src/lib/mentorados.ts:20-26` | Mais uma entrada `migrados` |
| `SITUACOES` + bloco condicional da pausa | `src/components/modules/ficha/aba-cadastro.tsx:130-158` | O campo "Plano contratado" segue o mesmo molde do `campos.situacao === "pausado"` |
| `salvarSituacao` | `src/lib/data/escritas.ts:327` | Ganha `plano_contratado` no payload, com a mesma regra "só nesta situação" da pausa |
| `SituacaoMentorado` (selo) | `src/components/modules/comum/celulas.tsx:63` | Mais um ramo `migrado` |
| `delSessao` | `src/lib/data/escritas.ts:116` | Passa a chamar a rpc: os dois chamadores (ficha e tela Sessões) herdam a correção |
| `ConfirmDialog` + `useEscrita("excluir", …)` | `src/components/modules/ficha/aba-sessoes.tsx:68,118` | Mesmo molde na tela Sessões |
| `blocos1a1` | `src/lib/sessoes.ts` | A chave do bloco ("aguardando") decide se a coluna Excluir aparece |
| `semSessao30` | `src/lib/painel.ts:118` | Passa a devolver a data de referência (`ref`), usada para casar o acompanhamento |
| `pesquisas` | `src/lib/painel.ts:140` | Recebe os envios e aplica `estadoEnvio` antes de contar |
| `linkWhatsapp` | `src/lib/links.ts:11` | `linkWhatsappComTexto` usa o mesmo número e acrescenta `?text=` |
| `ListaAtencao` + botão Contatar | `src/components/modules/dashboard/dashboard.tsx:324-347` | Mesmas colunas novas nas listas `risco` e `nps-pend` |
| `useEscrita` | `src/components/shell/use-escrita.ts:16` | Recarrega o dataset depois da escrita: o contador atualiza sem código novo (AGD-05) |
| `agruparGrupo`, `ehGrupo`, `ETAPA_IMPLEMENTACAO`, `ETAPA_PLANTAO` | `src/lib/sessoes.ts` | Contam encontros realizados e presenças do engajamento |
| `BarChart` / `ChartCard` | `src/components/ui/bar-chart.tsx`, `chart-card.tsx` | Gráfico da distribuição por faixa |
| Fixtures | `src/test/fixtures.ts` | Ganham as duas tabelas novas e casos de cada ajuste |

### Integration Points

| System | Integration Method |
| ------ | ------------------ |
| `sync-google-calendar` (Deno) | Uma consulta `select google_event_id from sessoes_descartadas` antes do laço; `if (descartados.has(ev.id)) { descartadas++; continue; }` logo depois do filtro de cancelados |
| Carga (`leituras.carregarTudo`) | Duas `lista(...)` novas: `acompanhamento_sem_sessao` (todos os papéis) e `nps_envios` (`doCompleto`, só quem vê financeiro, como `nps_respostas`) |
| RLS | `get_my_role()` como nas migrations de 13/10 e 29/10 |

---

## Components

### Migration `20261124a_situacao_migrado.sql` (Ajuste 01)

- **Purpose**: Aceitar `migrado` e guardar o plano.
- **Location**: `supabase/migrations/`
- **Conteúdo**:
  - `alter table mentorados add column if not exists plano_contratado text;`
  - Bloco `do $$` que acha e derruba qualquer CHECK existente sobre `situacao` (o nome não está no repo) e cria `mentorados_situacao_check check (situacao in ('ativo','pausado','cancelado','migrado'))`.
  - `mentorados_plano_migrado check (situacao is distinct from 'migrado' or nullif(btrim(plano_contratado), '') is not null)` (SIT-05).
  - Revisão do trigger `sync_cancelado_situacao()`: a T1 lê o corpo em produção (`pg_get_functiondef`). Se ele mapeia `cancelado` por igualdade com `'cancelado'`, `migrado` já sai `cancelado = false` e o trigger não muda; se mapeia por "não é ativo", a migration reescreve.
- **Reuses**: o padrão `if not exists` das migrations de 29/10.

### Migration `20261124b_sessoes_descartadas.sql` (Ajuste 02)

- **Purpose**: Exclusão que o sync respeita.
- **Conteúdo**:
  - `create table sessoes_descartadas (google_event_id text primary key, mentorado_id uuid references mentorados(id) on delete cascade, etapa text, data date, descartado_por uuid default auth.uid(), descartado_em timestamptz not null default now());`
  - RLS: `select` e `insert` para `get_my_role() = 'admin'`; sem `update`/`delete`.
  - `create function excluir_sessao(p_id uuid) returns uuid language plpgsql security invoker`: lê a sessão, grava o evento em `sessoes_descartadas ... on conflict do nothing` se `google_event_id` não é nulo, apaga a sessão e devolve o id; sessão não encontrada ou não apagada (RLS) → `raise exception` (a transação desfaz o descarte, AGD-08).
- **Por que `security invoker`**: o RLS de `sessoes` continua decidindo quem apaga; a função não amplia permissão.

### Migration `20261124c_acompanhamento_sem_sessao.sql` (Ajuste 03)

- **Conteúdo**:
  - `create table acompanhamento_sem_sessao (mentorado_id uuid primary key references mentorados(id) on delete cascade, referencia date not null, status text not null check (status in ('pendente','contatado','sem_resposta','aguardando','agendado')), ultimo_contato date, atualizado_em timestamptz not null default now(), atualizado_por uuid default auth.uid());`
  - RLS: `select` para `authenticated`; `insert`/`update` para `admin`.
- **Por que uma linha por mentorado com `referencia`**: a entrada no indicador é identificada pela data de referência (última 1:1 concluída, ou o fechamento). Linha com outra `referencia` é de uma entrada antiga e vale como "Pendente" (ACP-05). Sem job, sem gatilho: a regra de entrada continua só no `painel.ts`.

### Migration `20261124d_nps_envios.sql` (Ajuste 06)

- **Conteúdo**:
  - `create table nps_envios (id uuid primary key default gen_random_uuid(), mentorado_id uuid not null references mentorados(id) on delete cascade, sessao_id uuid not null references sessoes(id) on delete cascade, enviado_em date not null, enviado_por uuid default auth.uid(), criado_em timestamptz not null default now());` + índice `(sessao_id, enviado_em desc)`.
  - RLS: `select` para `admin` e `diretoria`; `insert` para `admin`; sem `update`/`delete` (NPS-10).

### `src/lib/acompanhamento.ts` (novo, puro)

- **Purpose**: O status que a lista mostra.
- **Interfaces**:
  - `STATUS_ACOMPANHAMENTO: readonly { valor: StatusAcompanhamento; rotulo: string }[]` — os 5 da ACP-02, nesta ordem.
  - `acompanhamentoDe(registro: Acompanhamento | undefined, referencia: string): { status: StatusAcompanhamento; ultimoContato: string | null }` — registro ausente ou de outra `referencia` → `pendente` e `null` (ACP-04, ACP-05).
  - `dataDoContato(statusNovo, dataAtual: string | null, hoje: string): string | null` — `contatado` ("Contato realizado") → `hoje`, por cima da data anterior; outro status → mantém `dataAtual` (ACP-07, resposta do CX de 24/11).

### `src/lib/nps.ts` (estende)

- **Interfaces**:
  - `estadoEnvio(envios: readonly NpsEnvio[], sessaoId: string, hoje: string): { estado: "pendente_envio" | "aguardando" | "recontatar"; tentativas: number; ultimo: string | null }` — `aguardando` = última tentativa com 0 a 9 dias; `recontatar` = 10+ (NPS-06, NPS-07, NPS-11, NPS-12). `PRAZO_REENVIO_NPS_DIAS = 10` em `constantes.ts`.
  - `mensagemNps(nome: string, etapa: string | null, mentor: string | null, link: string): string` — primeiro nome; etapa ou mentor nulos saem da frase sem deixar "null".

### `src/lib/links.ts` (estende)

- `linkWhatsappComTexto(valor, texto): string | null` — número reconhecido → `https://wa.me/<n>?text=<encodeURIComponent(texto)>`; link http(s) gravado → o link sem texto; resto → `null`.

### `src/lib/painel.ts` (modifica)

- `Risco` ganha `ref: string` e `acompanhamento: { status; ultimoContato }`.
- `pesquisas` recebe `dados.npsEnvios`, descarta as linhas `aguardando` e anexa `estado`, `tentativas`, `ultimo` às que ficam; o contador `npsSessao` conta só as que ficam (NPS-05 a NPS-08).
- `numeros` ganha `migrados`.

### `src/lib/engajamento.ts` (novo, puro)

- **Interfaces**:
  - `PESOS_ENGAJAMENTO = { umAUm: 0.4, implementacao: 0.25, plantao: 0.2, marcos: 0.15 }`, `FAIXAS_ENGAJAMENTO = [{ min: 75, rotulo: "Alto" }, { min: 50, "Moderado" }, { min: 25, "Baixo" }, { min: 0, "Muito baixo" }]` — com `// ponytail:` dizendo que são as sugestões do documento até a liderança fechar.
  - `janela(hoje, fechamento, n): { inicio: string; dias: number }` (ENG-02).
  - `engajamentoDe(dados, mentorado, hoje, n): { pct: number | null; faixa: string; criterios: Criterio[] }` (ENG-03 a ENG-09, ENG-11).
  - `distribuicao(dados, hoje, n): { faixas: { rotulo; n }[]; semDados: number; lista: { mentorado; pct; faixa }[] }` — só ativos, lista do menor para o maior (ENG-01, ENG-10).

### Telas

| Tela | Mudança | Requisitos |
| ---- | ------- | ---------- |
| `ficha/aba-cadastro.tsx` | `migrado` em `SITUACOES`; campo "Plano contratado" com o molde da pausa; validação antes de `executar` | SIT-01 a SIT-08 |
| `comum/celulas.tsx` | Selo `migrado` (`variant="neutral"` ou o mais próximo que o DS tiver) | SIT-09 |
| `mentorados/mentorados.tsx` | Filtro "Somente migrados" | SIT-10 |
| `dashboard/dashboard.tsx` | Legenda do card de ativos; colunas Status/Último contato na lista `risco`; Contatar/Marcar como enviado/estado nas `nps-pend`; nova `dica` em `sem-subida`; seção Engajamento | SIT-12, ACP-*, NPS-*, MRC-03, ENG-10/11 |
| `dashboard/engajamento.tsx` (novo) | Seção: filtro 30/60/90 (`SegmentedControl`), `BarChart`, contagem sem dados, tabela com linha expansível dos critérios | ENG-10, ENG-11 |
| `sessoes/sessoes.tsx` | Coluna "Excluir" só no bloco aguardando, com `ConfirmDialog` | AGD-01 a AGD-03, AGD-05 |
| `sync-google-calendar/index.ts` | Lista de descartados antes do laço; `continue`; `descartadas` no JSON | AGD-06 |

### Diagnósticos (Ajustes 04 e 05)

- `scripts/diagnostico/implementacao.sql` — CTE dos ativos sem implementação concluída (mesma regra de `implementacaoDe`), cruzada com (a) `circle_presencas` com `erro` cujo `email` casa com o do mentorado (`lower`) ou cujo `payload` contém o nome, (b) `sessoes` de implementação com status ≠ `Concluída`, (c) `sessoes` de implementação concluídas antes do fechamento. Só `select`.
- `scripts/diagnostico/marcos.sql` — para cada ativo com contrato assinado: referência que o indicador usa, último `updated_at` de qualquer status, último `CONCLUIDO`/`passou`, e uma coluna `causa` (`marco atualizado sem concluir`, `concluído com data antiga`, `nunca subiu`). Só `select`.
- `docs/planejamento/conferencia-implementacao-marcos.md` — o resultado, sem e-mail nem nome completo.

Causas que o código já sugere (a confirmar no diagnóstico):

| Ajuste | Hipótese | Onde |
| ------ | -------- | ---- |
| 04 | Presença do Circle de quem tem outro e-mail no Circle: o webhook não casa (`ilike email`) e grava só em `circle_presencas.erro` | `supabase/functions/circle-presenca/index.ts:130` |
| 04 | Encontro lançado à mão e nunca confirmado: `implementacaoDe` exige `Concluída` | `src/lib/sessoes.ts:30` |
| 05 | Marco atualizado em progresso/critérios sem virar `CONCLUIDO`: por regra, não é subida | `src/lib/painel.ts:132` |
| 05 | Marco concluído com `data` antiga (data do fato, não da gravação): a referência fica velha | `src/lib/painel.ts:133` |

---

## Data Models

```typescript
// src/lib/data/esquemas.ts — ESQUEMAS ganha:
acompanhamento_sem_sessao: z.object({
  mentorado_id: z.string(),
  referencia: z.string(),
  status: z.enum(["pendente", "contatado", "sem_resposta", "aguardando", "agendado"]),
  ultimo_contato: z.string().nullable(),
}),
nps_envios: z.object({
  id: z.string(),
  mentorado_id: z.string(),
  sessao_id: z.string(),
  enviado_em: z.string(),
}),
// mentorados ganha plano_contratado: z.string().nullable()
// Dataset ganha acompanhamentos: Acompanhamento[]; npsEnvios: NpsEnvio[]
```

**Relationships**: as três tabelas novas apontam para `mentorados` com `on delete cascade`; `nps_envios` também para `sessoes`. Excluir o mentorado leva tudo junto, e o `resumoExclusao` da ficha não precisa contá-las (não são dados que o CX perderia sem saber).

---

## Error Handling Strategy

| Error Scenario | Handling | User Impact |
| -------------- | -------- | ----------- |
| `migrado` sem plano | Validação na ficha antes da escrita; CHECK no banco como rede | "Informe o plano contratado"; nada gravado |
| RLS recusa a exclusão | `excluir_sessao` levanta exceção; a transação desfaz o descarte; `conferir` devolve `ok: false` | Toast de erro; a linha fica |
| Falha ao ler `sessoes_descartadas` no sync | `throw`: a rodada para com erro (fail-fast) | Nenhuma sessão recriada; o sync aparece com erro no log da função |
| Upsert do acompanhamento falha | `useEscrita` mostra o erro; o dataset não muda | Toast; a lista mostra o valor gravado antes |
| Insert do envio falha | Idem | Toast; a linha continua na lista |
| Linha nova fora do schema Zod | `validarLinhas` descarta e loga, como hoje | Linha ausente na lista; `console.error` com o nome da tabela |

---

## Risks & Concerns

| Concern | Location (file:line) | Impact | Mitigation |
| ------- | -------------------- | ------ | ---------- |
| Nome e corpo do CHECK de `situacao` e do trigger `sync_cancelado_situacao` não estão no repo (criados pelo painel do Supabase) | `ARCHITECTURE.md:1008-1013` | Migration que supõe o nome falha em produção, ou `migrado` vira `cancelado = true` | T1 é PoC: lê `pg_get_constraintdef` e `pg_get_functiondef` em produção antes de escrever a migration |
| Policies de `delete` em `sessoes` não estão no repo | `supabase/migrations/` | A rpc `security invoker` pode ser recusada para `admin` se a policy for outra | T1 lê `pg_policies` de `sessoes` |
| Sync e exclusão concorrentes | `sync-google-calendar/index.ts:211` | Sync que leu a lista antes da exclusão e ainda acha a sessão faz `update` numa linha que já não existe (0 linhas, inofensivo); se não acha, cria de novo naquela rodada | A rodada seguinte não acha a sessão e pula o evento; a recriação só acontece numa janela de segundos. Aceito: `ponytail:` no código |
| Edge function sem teste no runner | `supabase/functions/*` | A mudança do sync não tem teste automático | Mudança de 4 linhas; verificação por invocação manual no Execute (resposta JSON com `descartadas`) |
| `nps_respostas` sem `sessao_id` | `src/lib/data/esquemas.ts:238` | Resposta a uma sessão antiga, dada depois de uma nova, encerra a pendência da nova | Mantém o vínculo de hoje (assumption da spec); `sessao_id` na resposta é outra feature |
| `dashboard.tsx` com 22 KB e várias listas | `src/components/modules/dashboard/dashboard.tsx` | Mais colunas deixam o arquivo maior | A seção de engajamento vai para `engajamento.tsx`; as colunas novas são células pequenas |

### Leitura em produção (T1, 2026-12-02, só `select`)

Projeto `matgynpiscyoshnjzolo`, via Management API. Nenhuma escrita.

- **CHECK de `situacao`**: existe, `mentorados_situacao_check`, definição `CHECK ((situacao = ANY (ARRAY['ativo'::text, 'pausado'::text, 'cancelado'::text])))`. É o único CHECK da tabela `mentorados`. A T2 derruba esse nome e cria o de 4 valores.
- **Trigger `trg_sync_cancelado_situacao`** (`BEFORE INSERT OR UPDATE`, função `sync_cancelado_situacao()`): mapeia `cancelado` por igualdade (`new.cancelado := (new.situacao = 'cancelado')` quando a situação muda ou no insert com situação diferente de `ativo`). Limpa `pausado_em` e `retorno_previsto` quando `situacao <> 'pausado'`.
  - Veredito: `migrado` sai com `cancelado = false` **sem mudar o trigger**. A T2 não reescreve a função.
- **Policies de `sessoes`**: `sessoes_admin_all` (`ALL`, `get_my_role() = 'admin'`, com `with_check` igual), `sessoes_diretoria_select`, `sessoes_mentor_select` e `sessoes_mentor_update`. `get_my_role()` é `security definer` e lê `profiles`.
  - Veredito: `admin` tem `delete` em `sessoes`; `diretoria` e `mentor` não têm policy de `delete`. A rpc `security invoker` da T11 funciona para `admin` e é recusada para os outros, como o AGD-04 pede.

---

## Tech Decisions

| Decision | Choice | Rationale |
| -------- | ------ | --------- |
| Exclusão de sessão vinda do Google | Evento descartado + rpc transacional (opção A) | Única que não mexe em leitura nenhuma nem escreve fora. **Vira AD-014** em `docs/decisions/` (o sync passa a ter uma lista de exclusão) |
| Reset do acompanhamento a cada entrada | Casar pela data de referência, sem job | Regra de entrada mora só no `painel.ts`; um job duplicaria a regra no banco |
| Tentativas de NPS | Tabela append-only, estado calculado no front | Histórico de graça (NPS-10); o estado depende de "hoje", que é do cliente (AD-007) |
| Pesos e faixas | Constantes com `ponytail:` | Configuração pela tela é YAGNI enquanto a liderança não fechou os valores |
| Valores do status do acompanhamento | Chaves curtas sem acento no banco (`contatado`), rótulos na tela | O CHECK fica estável se o rótulo mudar |
