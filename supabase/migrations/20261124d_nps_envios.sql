-- Envio e reenvio da pesquisa de satisfação (Ajuste 06 do CX).
--
-- Tabela append-only: cada clique em "Marcar como enviado" é uma tentativa
-- (NPS-10). Sem policy de update e delete; o estado "aguardando/recontatar"
-- é calculado no front a partir da última tentativa da sessão.

begin;

create table if not exists nps_envios (
  id uuid primary key default gen_random_uuid(),
  mentorado_id uuid not null references mentorados(id) on delete cascade,
  sessao_id uuid not null references sessoes(id) on delete cascade,
  enviado_em date not null,
  enviado_por uuid default auth.uid(),
  criado_em timestamptz not null default now()
);

create index if not exists nps_envios_sessao_idx on nps_envios (sessao_id, enviado_em desc);

alter table nps_envios enable row level security;
drop policy if exists nps_envios_select on nps_envios;
create policy nps_envios_select on nps_envios
  for select to authenticated using (get_my_role() in ('admin', 'diretoria'));
drop policy if exists nps_envios_insert on nps_envios;
create policy nps_envios_insert on nps_envios
  for insert to authenticated with check (get_my_role() = 'admin');
revoke all on nps_envios from anon, authenticated;
grant select, insert on nps_envios to authenticated;

commit;
