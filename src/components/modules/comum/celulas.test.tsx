import { renderToStaticMarkup } from "react-dom/server";
import { describe, expect, it } from "vitest";

import { SituacaoMentorado } from "./celulas";

const html = (situacao: string | null) => renderToStaticMarkup(<SituacaoMentorado mentorado={{ situacao, cancelado: false }} />);

describe("SituacaoMentorado (SIT-09)", () => {
  it("migrado mostra o selo 'migrado'", () => {
    expect(html("migrado")).toContain(">migrado</span>");
  });

  it("ativo continua sem selo", () => {
    expect(html("ativo")).toBe("");
  });
});
