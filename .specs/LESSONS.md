# LESSONS - auto-maintained by scripts/lessons.py

> Machine-owned. Do NOT hand-edit. Changes are overwritten on the next `lessons.py` write.
> Canonical state lives in `.specs/lessons.json`. Edit lessons only via the script.
> promote_threshold=2 distinct features · window_days=45 · quarantine_threshold=2

## Confirmed (load these at Specify/Design)

Corroborated across multiple features. Safe to apply as guidance.

_none_

## Candidates (under observation - do NOT load as guidance yet)

Seen once or not yet corroborated. Tracked, not trusted.

### L-003 - Assert each new table cell by its exact value in its own row, using fixture values that no other column of that row shares
- signal: `surviving_mutant` · recurrence: 1 feature(s) · scope: `components` · harmful: 0
- features: ajustes-cx
- evidence: M10,M11 src/components/modules/dashboard/dashboard.tsx:459-460 (components)
- last seen: 2026-12-02T14:10:35Z

### L-004 - Every displayed value an AC names needs an exact-value render assertion, not only the pure function that computes it
- signal: `ac_gap` · recurrence: 1 feature(s) · scope: `components` · harmful: 0
- features: ajustes-cx
- evidence: NPS-10 src/components/modules/dashboard/dashboard.test.tsx:443 (components)
- last seen: 2026-12-02T14:10:35Z

### L-005 - A diagnostic query must return the population the AC names; filter to the subset in a separate column, not a WHERE
- signal: `ac_gap` · recurrence: 1 feature(s) · scope: `scripts/diagnostico` · harmful: 0
- features: ajustes-cx
- evidence: MRC-01 scripts/diagnostico/marcos.sql:37 (scripts/diagnostico)
- last seen: 2026-12-02T14:10:36Z

## Quarantined (failed when applied - ignore)

A confirmed lesson that recurred alongside failure. Kept for the maintainer to review.

_none_
