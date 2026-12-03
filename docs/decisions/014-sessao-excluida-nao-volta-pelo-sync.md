# AD-014 — Sessão excluída não volta pelo sync: o evento do Google vira "descartado"

- **Status**: active
- **Date**: 2026-12-02
- **Scope**: migration `20261124b_sessoes_descartadas.sql` (tabela `sessoes_descartadas`, rpc `excluir_sessao`), `delSessao` em `src/lib/data/escritas.ts`, edge function `sync-google-calendar`, tela Sessões (fila "Aguardando confirmação") e aba Sessões da ficha.

## Contexto

Excluir uma sessão não adiantava: a linha de `sessoes` nasce de um evento do Google Agenda, e
o `sync-google-calendar` lê o calendário inteiro a cada rodada. Apagada a linha, o evento
seguia lá, o sync não achava sessão para o `google_event_id` dele e a recriava. O CX
confirmou (2026-11-24) que a exclusão "não funciona" por isso.

## Decisão

Opção A: **evento descartado**.

- `sessoes_descartadas(google_event_id primary key, mentorado_id, etapa, data, descartado_por, descartado_em)`.
  RLS: `select` e `insert` só para `admin`; sem `update` nem `delete`, o descarte é definitivo.
- `excluir_sessao(p_id uuid)` (`security invoker`) lê a sessão, grava o evento em
  `sessoes_descartadas ... on conflict do nothing` (só se há `google_event_id`), apaga a linha e
  devolve o id. Sessão inexistente ou não apagada (o RLS filtra o `delete` sem erro) levanta
  exceção, e a transação desfaz o descarte: nunca fica evento descartado sem a exclusão.
- `delSessao` chama a rpc, para a tela Sessões e para a ficha (AGD-07): as duas exclusões são a
  mesma transação.
- O sync lê `sessoes_descartadas` uma vez antes do laço e pula (`continue`) o evento descartado,
  contando em `descartadas` no JSON. Se a leitura falha, a rodada para com erro (fail-fast):
  seguir sem a lista recriaria tudo que foi excluído. O id do evento não muda quando ele é
  movido ou renomeado, então o descarte vale também para o evento editado.

## Opções recusadas

| Opção | Como | Veredito |
| ----- | ---- | -------- |
| **A. Evento descartado** | Tabela de descartes e rpc transacional; o sync pula o evento | Escolhida: uma tabela e uma consulta no sync, nenhuma leitura do app muda |
| B. Exclusão lógica | Coluna `descartada` em `sessoes` | Recusada: painel, matriz, sessões, ficha e faturamento dos mentores passariam a filtrar a coluna, e um filtro esquecido recoloca a sessão excluída no número |
| C. Apagar o evento no Google | O sync ou a tela chama a API do Calendar | Recusada: escrita externa e destrutiva; o evento é da agenda do CX ou do mentor e pode servir a outra coisa |

## Consequências

- Evento descartado não é reativado pelo app. Para a sessão voltar, apaga-se a linha de
  `sessoes_descartadas` direto no banco (nenhuma policy de `delete` existe de propósito).
- Só `admin` exclui hoje: `sessoes_admin_all` dá o `delete`, diretoria e mentor não têm policy
  (lido em produção na T1, ver `design.md`, Risks).
- A edge function `sync-google-calendar` não tem teste automático (sem runner Deno no repo):
  a mudança é verificada por `deno check` e por invocação manual (resposta com `descartadas`).
- O desenho da tela de exclusão segue aberto com o CX; esta decisão independe dele.
