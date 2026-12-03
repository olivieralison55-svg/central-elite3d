-- Situação `migrado` e plano contratado (Ajuste 01 do CX).
--
-- `migrado` é a quarta situação de `mentorados`. O plano contratado (texto livre,
-- ex.: "Vitalício") é obrigatório só nela. O trigger sync_cancelado_situacao()
-- não muda: ele mapeia `cancelado` por igualdade com 'cancelado', então `migrado`
-- sai com cancelado = false e limpa pausado_em/retorno_previsto (lido em produção
-- na T1, ver design.md).

begin;

alter table mentorados add column if not exists plano_contratado text;

-- O CHECK existente de `situacao` se chama mentorados_situacao_check (T1) e só
-- aceita 3 valores. Derruba e recria com os 4; rodar de novo é inofensivo.
alter table mentorados drop constraint if exists mentorados_situacao_check;
alter table mentorados add constraint mentorados_situacao_check
  check (situacao in ('ativo', 'pausado', 'cancelado', 'migrado'));

alter table mentorados drop constraint if exists mentorados_plano_migrado;
alter table mentorados add constraint mentorados_plano_migrado
  check (situacao is distinct from 'migrado' or nullif(btrim(plano_contratado), '') is not null);

commit;
