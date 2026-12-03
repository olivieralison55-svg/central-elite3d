import type { Acompanhamento } from "./data/esquemas";

// Acompanhamento de "sem sessão há +30 dias" (Ajuste 03): o status que a lista mostra e a data
// do último contato. Regra pura; quem grava é `salvarAcompanhamento`.

export type StatusAcompanhamento = Acompanhamento["status"];

// ACP-02: os cinco, nesta ordem. A chave é a do CHECK do banco; o rótulo é o da tela.
export const STATUS_ACOMPANHAMENTO: readonly { valor: StatusAcompanhamento; rotulo: string }[] = [
  { valor: "pendente", rotulo: "Pendente de contato" },
  { valor: "contatado", rotulo: "Contato realizado" },
  { valor: "sem_resposta", rotulo: "Sem resposta" },
  { valor: "aguardando", rotulo: "Aguardando agendamento" },
  { valor: "agendado", rotulo: "Agendado" },
];

// ACP-04 e ACP-05: o registro só vale para a entrada que o gravou. Sem registro, ou com outra
// data de referência (o mentorado saiu da lista e voltou), é "Pendente de contato" e sem data.
export function acompanhamentoDe(
  registro: Acompanhamento | undefined,
  referencia: string,
): { status: StatusAcompanhamento; ultimoContato: string | null } {
  if (!registro || registro.referencia !== referencia) return { status: "pendente", ultimoContato: null };
  return { status: registro.status, ultimoContato: registro.ultimo_contato };
}

// ACP-07: "Contato realizado" grava hoje, por cima da data anterior; qualquer outro status
// mantém a data gravada.
export function dataDoContato(statusNovo: StatusAcompanhamento, dataAtual: string | null, hoje: string): string | null {
  return statusNovo === "contatado" ? hoje : dataAtual;
}
