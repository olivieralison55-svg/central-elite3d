import { readFileSync } from "node:fs";
import { join } from "node:path";
import { fileURLToPath } from "node:url";
import { describe, expect, it } from "vitest";
import { z } from "zod";

import { ETAPA_ORD, ETAPAS, ETAPAS_GRUPO, LINK_PESQUISA_SESSAO, ordemDaEtapa, PRAZO_REENVIO_NPS_DIAS } from "./constantes";

const RAIZ = fileURLToPath(new URL("../..", import.meta.url));
const SYNC = readFileSync(join(RAIZ, "supabase/functions/sync-google-calendar/index.ts"), "utf8");

// O valor de `const <nome> ... = [ ... ];` (ou `{ ... };`) no código da function. Importar o
// arquivo rodaria o `Deno.serve`; o literal é JavaScript puro, então é avaliado sozinho e passa
// pelo Zod antes de ser lido.
function literalDoSync<T>(nome: string, esquema: z.ZodType<T>): T {
  const achado = new RegExp(`^const ${nome}\\b[^=\\n]*=\\s*([[{][\\s\\S]*?^[\\]}]);`, "m").exec(SYNC);
  if (!achado) throw new Error(`${nome} não encontrado no sync-google-calendar`);
  const valor: unknown = new Function(`return (${achado[1]});`)();
  return esquema.parse(valor);
}

const TRILHA = literalDoSync("TRILHA", z.array(z.object({ etapa: z.string(), ordem: z.number() })));

describe("constantes de domínio (TEST-04, OPS-03)", () => {
  it("TEST-04: as etapas da TRILHA do sync-google-calendar são as de ETAPAS, na mesma ordem", () => {
    expect(TRILHA.map((t) => t.etapa)).toEqual([...ETAPAS]);
  });

  it("TEST-04: a ordem de cada etapa da TRILHA é a de ETAPA_ORD, de 1 a 12", () => {
    expect(TRILHA.map((t) => [t.etapa, t.ordem])).toEqual(ETAPAS.map((etapa) => [etapa, ETAPA_ORD[etapa]]));
    expect(TRILHA.map((t) => t.ordem)).toEqual([1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]);
  });

  it("ETAPAS_GRUPO tem as ordens 90 e 91; etapa fora das duas listas fica com 99", () => {
    expect(ETAPAS_GRUPO.map((etapa) => ETAPA_ORD[etapa])).toEqual([90, 91]);
    expect(ETAPAS_GRUPO.map(ordemDaEtapa)).toEqual([90, 91]);
    expect(ordemDaEtapa("Checkup 10")).toBe(12);
    expect(ETAPA_ORD["Mentoria avulsa"]).toBeUndefined();
    expect(ordemDaEtapa("Mentoria avulsa")).toBe(99);
  });
});

describe("reenvio da pesquisa de sessão (NPS-02, NPS-07)", () => {
  it("o link do formulário começa com https:// e o prazo de reenvio é de 10 dias", () => {
    expect(LINK_PESQUISA_SESSAO.startsWith("https://")).toBe(true);
    expect(PRAZO_REENVIO_NPS_DIAS).toBe(10);
  });
});
