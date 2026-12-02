-- Acompanhamento de "sem sessão há +30 dias" (Ajuste 03 do CX).
--
-- Uma linha por mentorado. `referencia` é a data que fez o mentorado entrar no
-- indicador (última 1:1 concluída, ou o fechamento): linha com outra `referencia`
-- é de uma entrada antiga e a tela a trata como "Pendente de contato" (ACP-05).
-- Sem job nem gatilho: a regra de entrada continua só no painel.ts.

begin;

create table if not exists acompanhamento_sem_sessao (
  mentorado_id uuid primary key references mentorados(id) on delete cascade,
  referencia date not null,
  status text not null check (status in ('pendente','contatado','sem_resposta','aguardando','agendado')),
  ultimo_contato date,
  atualizado_em timestamptz not null default now(),
  atualizado_por uuid default auth.uid()
);

alter table acompanhamento_sem_sessao enable row level security;
drop policy if exists acompanhamento_sem_sessao_select on acompanhamento_sem_sessao;
create policy acompanhamento_sem_sessao_select on acompanhamento_sem_sessao
  for select to authenticated using (true);
drop policy if exists acompanhamento_sem_sessao_insert on acompanhamento_sem_sessao;
create policy acompanhamento_sem_sessao_insert on acompanhamento_sem_sessao
  for insert to authenticated with check (get_my_role() = 'admin');
drop policy if exists acompanhamento_sem_sessao_update on acompanhamento_sem_sessao;
create policy acompanhamento_sem_sessao_update on acompanhamento_sem_sessao
  for update to authenticated using (get_my_role() = 'admin') with check (get_my_role() = 'admin');
revoke all on acompanhamento_sem_sessao from anon, authenticated;
grant select, insert, update on acompanhamento_sem_sessao to authenticated;

commit;
