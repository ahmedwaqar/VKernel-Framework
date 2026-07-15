# Decision 0001: initial release scope

Status: accepted for implementation
Date: 2026-07-14

## Decisions

- Relational labeled transition systems are authoritative.
- Executable successor generators prove soundness; exhaustive generators also
  prove completeness.
- The first execution profile is single-core and sequentially consistent.
- Interrupt arrival is represented by explicit nondeterministic transitions.
- The first scheduling library implements fixed-priority preemptive scheduling
  with configurable equal-priority time slicing.
- The first storage integration uses queued block I/O and completion events.
  DMA and crash recovery are later extensions.
- Production-code refinement is outside the initial release.
- The initial expressiveness target is FreeRTOS Kernel V11.3.0, upstream tag
  `V11.3.0` at release commit `9b777ae`, with an explicit,
  case-study-local configuration subset. No unselected FreeRTOS feature is
  implicitly modeled.
- The first FreeRTOS layer covers single-core tasks, scheduling, queues,
  synchronization, timeouts, task/ISR contexts, and allocation.

## Consequences

These choices constrain case studies, not the generic core. Multicore, weak
memory, DMA, crashes, and additional FreeRTOS features remain representable as
later libraries or profiles.
