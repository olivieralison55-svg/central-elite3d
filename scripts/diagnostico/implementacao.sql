-- Diagnóstico (somente leitura): ativos em "Sem sessão de implementação" e a evidência de presença
-- achada em outro lugar (IMP-01, IMP-02). Mesma regra de `implementacaoDe` (src/lib/sessoes.ts):
-- conta só a sessão da etapa de implementação com status `Concluída`.
-- Origem: `sessoes.circle_event_id` preenchido = webhook do Circle; nulo = lançado à mão na Central
-- (cobre o Google Meet).
with ativos as (
  select m.id, m.nome, m.email, m.data_fechamento
  from mentorados m
  where coalesce(nullif(m.situacao, ''), case when m.cancelado then 'cancelado' else 'ativo' end) = 'ativo'
),
sem_impl as (
  select a.* from ativos a
  where not exists (
    select 1 from sessoes s
    where s.mentorado_id = a.id and s.etapa = 'Sessão de Implementação Mensal' and s.status = 'Concluída'
  )
),
impl as (
  select s.* from sessoes s where s.etapa = 'Sessão de Implementação Mensal'
)
select
  a.id,
  a.nome,
  a.data_fechamento,
  -- (a) presenças do Circle que falharam e casam por e-mail ou por nome no payload
  (select count(*) from circle_presencas c
    where c.erro is not null
      and ((a.email is not null and lower(c.email) = lower(btrim(a.email)))
        or (a.nome is not null and c.payload::text ilike '%' || a.nome || '%'))) as circle_com_erro,
  (select string_agg(distinct c.erro, ' | ') from circle_presencas c
    where c.erro is not null
      and ((a.email is not null and lower(c.email) = lower(btrim(a.email)))
        or (a.nome is not null and c.payload::text ilike '%' || a.nome || '%'))) as erros_circle,
  -- (b) encontros de implementação não concluídos, por origem
  (select count(*) from impl i where i.mentorado_id = a.id and i.status is distinct from 'Concluída' and i.circle_event_id is not null) as nao_concluidos_circle,
  (select count(*) from impl i where i.mentorado_id = a.id and i.status is distinct from 'Concluída' and i.circle_event_id is null) as nao_concluidos_a_mao,
  (select string_agg(distinct coalesce(i.status, '(sem status)'), ', ') from impl i where i.mentorado_id = a.id and i.status is distinct from 'Concluída') as status_nao_concluidos,
  -- (c) presença concluída antes do fechamento (não deveria existir aqui: a regra a conta)
  (select count(*) from impl i where i.mentorado_id = a.id and i.status = 'Concluída' and a.data_fechamento is not null and i.data < a.data_fechamento) as concluidos_antes_fechamento
from sem_impl a
order by circle_com_erro desc, nao_concluidos_a_mao desc, a.nome;
