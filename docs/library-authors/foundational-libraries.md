# Foundational library author guide

Applies to **VKernel 0.1.0**.

Optional libraries import `VKernel.Module` and define ordinary Lean types for
their state, commands, and results. They must not add constructors to the core
or require a global kernel state.

The initial library umbrellas are:

- `VKernel.Libraries.Communication`: bounded FIFO, rendezvous, and correlated
  request/response;
- `VKernel.Libraries.Synchronization`: counting/binary semaphores and mutex
  ownership;
- `VKernel.Libraries.Time`: logical clock, timeout, delay, and timer behavior;
- `VKernel.Libraries.Memory`: abstract regions and a separated ownership
  allocator;
- `VKernel.Libraries.Scheduling`: task descriptions and fixed-priority and
  round-robin policy relations.

Specify allowed behavior relationally first. Add a `Contract` for each critical
invariant, and add an `Implementation` only when execution is useful. A finite
implementation must prove completeness before bounded exploration may call it
exhaustive. Library proofs should expose assumptions—capacity, ownership,
fairness, timing, or policy configuration—in their theorem statements.
