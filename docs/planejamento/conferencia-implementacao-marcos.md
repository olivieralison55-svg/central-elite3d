# Conferência dos indicadores: implementação e marcos (Ajustes 04 e 05)

Diagnóstico de 02/12/2026, somente leitura, em produção. Consultas: `scripts/diagnostico/implementacao.sql` e `scripts/diagnostico/marcos.sql` (só `select`). Mentorados citados por primeiro nome e inicial, sem e-mail.

**Exemplos do CX ainda pendentes.** O CX disse (24/11) que mandaria 2 ou 3 mentorados de exemplo, em especial de implementação feita no Google Meet. Eles não chegaram. Este relatório cobre o que o diagnóstico achou sozinho; quando os exemplos vierem, cruzar cada um com as duas consultas.

## Ajuste 04: "Sem sessão de implementação" (IMP-03)

Resultado: 44 ativos, e os 44 aparecem na lista. Nenhum tem evidência de presença em outro lugar.

| Verificação | Resultado |
| --- | --- |
| Linhas em `circle_presencas` (com ou sem erro) | **0**. A tabela está vazia |
| Sessões de "Sessão de Implementação Mensal", de qualquer status | **0** (nem do Circle, nem lançadas à mão) |
| Presença de implementação concluída antes do fechamento | 0 |
| Plantões de dúvida concluídos | 39, todos lançados à mão (`circle_event_id` nulo) |

Mentorados divergentes (com presença achada e não contada): **nenhum**. A lista está coerente com os dados que o banco tem.

**Causa.** Não é a regra de `implementacaoDe` (exige `Concluída`) nem e-mail divergente no Circle: não há nenhuma linha para divergir. O banco nunca recebeu uma implementação. Duas leituras possíveis, que o banco sozinho não separa:

1. O webhook do Circle nunca entregou nada (tabela vazia desde a criação). Conferir no Circle se o webhook está ativo e aponta para a função `circle-presenca`.
2. As implementações do Meet não foram lançadas na Central (o CX diz que o lançamento é à mão; só plantão foi lançado).

**Correção proposta (emenda desta spec, não código nesta task).**

- Conferir o webhook do Circle (configuração, não código).
- Com os exemplos do CX em mãos, lançar à mão as implementações já feitas (status `Concluída`) para os mentorados citados e ver a lista cair.
- Avaliar uma tela de lançamento de implementação no Meet, caso o lançamento à mão se mostre o caminho principal.

## Ajuste 05: "Sem subir de marco há +30 dias" (MRC-04)

Resultado: 34 dos 36 ativos com contrato assinado aparecem. A regra de hoje (opção A: só marco concluído conta) segue valendo; a tela agora a explica (MRC-03).

| Causa | Qtd |
| --- | --- |
| Nunca subiu (nenhum marco `CONCLUIDO`/`passou`) | 28 (25 com marco em andamento, 3 sem nenhum marco) |
| Concluído com data antiga (última subida há mais de 30 dias) | 5 |
| Marco atualizado sem concluir (gravado nos últimos 30 dias) | 1 |

Mentorados cujo marco foi atualizado nos últimos 30 dias e ainda aparecem (o caso do MRC-04):

| Mentorado | Causa | Correção |
| --- | --- | --- |
| Guilherme S. | Marco gravado em 10/11 sem virar concluído; a última subida é de 26/10 (37 dias) | Nenhuma de código: por regra, marco em andamento não é subida. Se o CX quiser que gravação conte, decidir a opção B |

Concluídos há mais de 30 dias (informativo, a regra está certa):

| Mentorado | Última subida |
| --- | --- |
| Arthur H. | 24/10 |
| Lucas C. | 24/10 |
| Guilherme A. | 24/10 |
| Leonardo I. | 24/10 |
| Juliano Z. | 26/10 |

Quatro dos cinco concluíram no mesmo dia (24/10), o que sugere carga em lote; a data é a do marco, não atraso do indicador.

**Pergunta que fica.** 25 mentorados têm marco em andamento e nenhum concluído. Se o CX espera que "em andamento" mostre movimento, a regra A não atende (decisão do CX; sem resposta até agora, vale a opção A).

**Correção proposta (emenda desta spec).** Nenhuma mudança de regra. Registrar a resposta do CX quando vier; se escolherem contar gravação, alterar `semSubida30` para usar o último `updated_at` de qualquer marco.
