# Assumption and axiom audit

`VKernel/Tests/AxiomAudit.lean` guards representative core, module,
automation, scheduling, FreeRTOS, filesystem, integration, and partitioning
theorems. The audit records any expected Lean foundational dependencies such as
propositional extensionality. No external proof engine or project axiom is in
the trusted base.

Model assumptions are ordinary theorem arguments or named structures:

- `TrustAssumptions` for architecture enforcement claims;
- `RelyGuarantee` and `AssumeGuarantee` for environmental interference;
- FreeRTOS configuration and fidelity exclusions;
- interference reports for covered and excluded channels;
- exhaustive-generator completeness before bounded absence claims.

CI rejects `sorry` and `admit`. Unresolved automation results remain typed
`Obligation` values or ordinary Lean goals; reports expose them through the
`unresolved` field rather than converting them into axioms.
