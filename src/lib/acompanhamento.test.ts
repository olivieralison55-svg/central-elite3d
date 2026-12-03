import { describe, expect, it } from "vitest";

import { acompanhamentoDe, dataDoContato, STATUS_ACOMPANHAMENTO, type StatusAcompanhamento } from "./acompanhamento";
import type { Acompanhamento } from "./data/esquemas";

const REGISTRO: Acompanhamento = { mentorado_id: "m1", referencia: "2026-10-01", status: "sem_resposta", ultimo_contato: "2026-11-10" };
const PENDENTE = { status: "pendente", ultimoContato: null };

describe("acompanhamento de quem está sem sessão há +30 dias (ACP-02, ACP-04, ACP-05, ACP-07)", () => {
  it("ACP-02: são cinco status, na ordem da tela", () => {
    expect(STATUS_ACOMPANHAMENTO.map((s) => s.rotulo)).toEqual([
      "Pendente de contato",
      "Contato realizado",
      "Sem resposta",
      "Aguardando agendamento",
      "Agendado",
    ]);
    expect(STATUS_ACOMPANHAMENTO.map((s) => s.valor)).toEqual(["pendente", "contatado", "sem_resposta", "aguardando", "agendado"]);
  });

  it("ACP-04: sem registro, o mentorado é Pendente de contato e sem data", () => {
    expect(acompanhamentoDe(undefined, "2026-10-01")).toEqual(PENDENTE);
  });

  it("ACP-05: registro de outra data de referência vale como Pendente de contato e sem data", () => {
    expect(acompanhamentoDe(REGISTRO, "2026-12-01")).toEqual(PENDENTE);
  });

  it("ACP-02 e ACP-03: na mesma referência, o status e a data gravados", () => {
    expect(acompanhamentoDe(REGISTRO, "2026-10-01")).toEqual({ status: "sem_resposta", ultimoContato: "2026-11-10" });
  });

  it("ACP-03: na mesma referência e sem data gravada, a data é null", () => {
    expect(acompanhamentoDe({ ...REGISTRO, ultimo_contato: null }, "2026-10-01")).toEqual({ status: "sem_resposta", ultimoContato: null });
  });

  it("ACP-07: Contato realizado grava hoje quando não havia data", () => {
    expect(dataDoContato("contatado", null, "2026-12-02")).toBe("2026-12-02");
  });

  it("ACP-07: Contato realizado grava hoje por cima da data anterior", () => {
    expect(dataDoContato("contatado", "2026-11-10", "2026-12-02")).toBe("2026-12-02");
  });

  it("ACP-07: qualquer outro status mantém a data gravada, com ou sem data", () => {
    const outros: StatusAcompanhamento[] = ["pendente", "sem_resposta", "aguardando", "agendado"];
    for (const status of outros) {
      expect(dataDoContato(status, "2026-11-10", "2026-12-02"), status).toBe("2026-11-10");
      expect(dataDoContato(status, null, "2026-12-02"), status).toBeNull();
    }
  });
});
