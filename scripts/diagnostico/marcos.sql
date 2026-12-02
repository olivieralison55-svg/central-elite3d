-- Diagnóstico (somente leitura): "Sem subir de marco há +30 dias" (MRC-01, MRC-02). Lista TODO ativo com
-- contrato `Assinado`; `no_indicador` diz se ele entra no indicador (referência > 30 dias). Mesma regra de
-- `semSubida30` (src/lib/painel.ts): ativo com contrato `Assinado`; subida = marco `CONCLUIDO` ou
-- `passou`, na `data` do marco, senão no `updated_at`; sem subida, vale `data_fechamento`.
with ativos as (
  select m.id, m.nome, m.data_fechamento
  from mentorados m
  where coalesce(nullif(m.situacao, ''), case when m.cancelado then 'cancelado' else 'ativo' end) = 'ativo'
    and m.contrato_status = 'Assinado'
),
subida as (
  select mm.mentorado_id, max(coalesce(mm.data::text, mm.updated_at::text)::date) as ultima_subida
  from mentorado_marcos mm
  where mm.status in ('CONCLUIDO', 'passou') and coalesce(mm.data::text, mm.updated_at::text) is not null
  group by mm.mentorado_id
),
gravacao as (
  select mm.mentorado_id, max(mm.updated_at) as ultimo_updated_at
  from mentorado_marcos mm group by mm.mentorado_id
),
base as (
  select a.id, a.nome, a.data_fechamento,
    s.ultima_subida,
    coalesce(s.ultima_subida, a.data_fechamento::date) as referencia,
    g.ultimo_updated_at
  from ativos a
  left join subida s on s.mentorado_id = a.id
  left join gravacao g on g.mentorado_id = a.id
)
select
  b.id, b.nome, b.data_fechamento, b.ultima_subida, b.referencia,
  current_date - b.referencia as dias,
  b.ultimo_updated_at,
  coalesce(current_date - b.referencia > 30, false) as no_indicador,
  case
    when b.ultimo_updated_at >= now() - interval '30 days' then 'marco atualizado sem concluir'
    when b.ultima_subida is null then 'nunca subiu'
    else 'concluído com data antiga'
  end as causa
from base b
order by dias desc nulls last;
