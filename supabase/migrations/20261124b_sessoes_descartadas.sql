-- Exclusão definitiva de agendamento (Ajuste 02 do CX).
--
-- `sessoes_descartadas` guarda o id do evento do Google de cada sessão excluída:
-- o sync-google-calendar pula esses eventos, então a sessão não volta na rodada
-- seguinte. `excluir_sessao` apaga a linha e grava o descarte na mesma transação
-- (design.md, opção A). É `security invoker`: o RLS de `sessoes` continua
-- decidindo quem apaga; a função não amplia permissão.

begin;

create table if not exists sessoes_descartadas (
  google_event_id text primary key,
  mentorado_id uuid references mentorados(id) on delete cascade,
  etapa text,
  data date,
  descartado_por uuid default auth.uid(),
  descartado_em timestamptz not null default now()
);

alter table sessoes_descartadas enable row level security;
drop policy if exists sessoes_descartadas_select on sessoes_descartadas;
create policy sessoes_descartadas_select on sessoes_descartadas
  for select to authenticated using (get_my_role() = 'admin');
drop policy if exists sessoes_descartadas_insert on sessoes_descartadas;
create policy sessoes_descartadas_insert on sessoes_descartadas
  for insert to authenticated with check (get_my_role() = 'admin');
-- Sem update nem delete: o descarte é definitivo.
revoke all on sessoes_descartadas from anon, authenticated;
grant select, insert on sessoes_descartadas to authenticated;

create or replace function excluir_sessao(p_id uuid) returns uuid
language plpgsql security invoker as $$
declare
  v_sessao sessoes%rowtype;
  v_apagada uuid;
begin
  select * into v_sessao from sessoes where id = p_id;
  if not found then
    raise exception 'sessão % não encontrada', p_id;
  end if;

  if v_sessao.google_event_id is not null then
    insert into sessoes_descartadas (google_event_id, mentorado_id, etapa, data)
    values (v_sessao.google_event_id, v_sessao.mentorado_id, v_sessao.etapa, v_sessao.data)
    on conflict (google_event_id) do nothing;
  end if;

  delete from sessoes where id = p_id returning id into v_apagada;
  -- RLS filtra o delete sem erro: 0 linhas desfaz o descarte pela exceção.
  if v_apagada is null then
    raise exception 'sessão % não pôde ser excluída', p_id;
  end if;
  return v_apagada;
end;
$$;

revoke all on function excluir_sessao(uuid) from public, anon;
grant execute on function excluir_sessao(uuid) to authenticated;

commit;
