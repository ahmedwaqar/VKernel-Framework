# FreeRTOS Kernel V11.3.0 profile

## Source and fidelity boundary

The expressiveness target is the upstream `FreeRTOS-Kernel` tag `V11.3.0`
(release commit `9b777ae`, published March 2026).
This is a behavioral specification profile, not a refinement proof about the C
implementation. The modeled configuration is single-core and sequentially
consistent, with preemption and equal-priority time slicing enabled, eight
priority levels, queue capacity four, and both static and dynamic allocation
abstracted as enabled.

SMP/AMP, weak-memory effects, DMA, cache-coherence effects, crash recovery, port
assembly, and production-code refinement are explicitly excluded. Their absence
is not an isolation or correctness assumption about a real deployed target.

## Feature construction

- task identities and Ready/Running/Blocked/Suspended behavior use
  `Task`, `TaskStatus`, and `TaskStep`;
- delay and unblock carry a logical wake tick;
- fixed-priority configuration uses the scheduling library;
- queues use the generic bounded FIFO and a profile-local blocking/timeout
  adapter;
- semaphores, mutexes, clocks, timers, and allocation are library aliases;
- task/interrupt API contexts use an explicit `Allowed` authority relation and
  operation footprints.

## Verified examples

`FreeRTOS.Proofs` establishes eligible selection, configured fixed-priority
behavior, exclusion of blocked and suspended tasks, queue bounds including the
blocking/timeout adapter, task/ISR authority separation, allocator framing, and
an interactively supplied priority-bound assumption.

`FreeRTOS.Counterexample` deliberately schedules a blocked task. Exhaustive
bounded exploration returns a trace with that violating step, demonstrating
that a false model is reported as a counterexample rather than as a failed
proof search.

## Reference material reviewed

- official FreeRTOS task-state documentation;
- official single-core/AMP/SMP scheduling documentation, using only the
  single-core subset selected here;
- official queue behavior documentation;
- official heap memory-management documentation;
- the upstream `FreeRTOS/FreeRTOS-Kernel` V11.3.0 release/tag.

This review checks terminology and feature boundaries. It does not turn the
behavioral profile into a proof about the production source.
