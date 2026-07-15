# VKernel tutorial path

Applies to **VKernel 0.1.0**. This path takes a user from a clean Lean project
to a verified RTOS service or scheduler model. Complete the tutorials in order;
each one uses the vocabulary established by the previous tutorial.

```mermaid
flowchart LR
  A[Install Lean and VKernel] --> B[Define relational behavior]
  B --> C[Run the same behavior]
  C --> D[Package a protocol]
  D --> E[Prove contracts]
  E --> F[Compose libraries or profiles]
  F --> G[Inspect assumptions and reports]
```

| Tutorial | Outcome | Suggested time |
|---|---|---:|
| [00 — Installation](00-installation-and-first-proof.md) | Build VKernel and check a first theorem | 15 min |
| [01 — Transition system](01-transition-system.md) | Define authoritative behavior and prove an invariant | 30 min |
| [02 — Execution and refinement](02-execution-and-refinement.md) | Add an emulator without creating a second semantics | 35 min |
| [03 — Standalone protocol](03-standalone-protocol.md) | Define a reusable referenced RTOS service | 45 min |
| [04 — Automation](04-automation-and-fallback.md) | Automate routine obligations and finish hard ones interactively | 30 min |
| [05 — Scheduler](05-scheduler.md) | State and prove a policy-neutral scheduler contract | 45 min |

## The modeling discipline

Every VKernel model should answer these questions before proof work begins:

1. What state is relevant to the property?
2. Which commands or events label state changes?
3. Which states are initially permitted?
4. Which transitions are permitted?
5. What is outside the model boundary?
6. Is the result a scenario, bounded search, invariant, or refinement proof?

```mermaid
flowchart TD
  Q[Property to verify] --> S[Minimal State]
  S --> T[Initial and Step relations]
  T --> P[Invariant or contract]
  T --> X[Executable implementation]
  X --> C{Completeness proved?}
  C -- no --> U[Simulation: can find violations]
  C -- yes --> B[Bounded exhaustive exploration]
  P --> L[Lean-checked theorem]
```

Keep the relational `Step` definition authoritative. Execution, automation,
composition, and refinement must all refer back to it. This prevents the
emulator and the proof model from silently disagreeing.
