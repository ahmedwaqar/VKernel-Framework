# VKernel 0.1.0 initial release

VKernel 0.1.0 provides a small Lean 4 foundation for modeling and verifying RTOS
behavior without prescribing a kernel architecture.

Highlights:

- relational transition, execution, reachability, invariant, observation, and
  refinement semantics;
- standalone components, protocols, typed instances, contracts, execution, and
  composition;
- Lean-native automation with explicit interactive fallback and `Unknown`;
- optional communication, synchronization, time, memory, and scheduling
  libraries;
- FreeRTOS Kernel V11.3.0 expressiveness profile;
- standalone filesystem/storage and optional interference integration;
- monolithic, microkernel, and partitioned architecture profiles;
- scoped isolation/freedom-from-interference evidence and negative examples.

The old prototype remains available through `VKernel.Legacy`; see the migration
guide. Production C refinement, multicore/weak-memory execution, DMA, cache
effects, crash recovery, and hardware enforcement refinement are outside this
release.
