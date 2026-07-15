# VKernel architecture and research roadmap

VKernel should grow as a family of small modules around one executable semantic
core. Each module has an operational meaning for emulation and a contract for
proof. Rich RTOS profiles are configurations of modules, not forks of the
kernel semantics.

## Current layers

1. **Vocabulary** — `Task`, `Channel`, `Action`, `Event`, and `State`.
2. **Policy** — `Scheduler` chooses a task identity. `fixedPriority` and
   `lowestIdFirst` are interchangeable examples.
3. **Mechanism** — `execute`, `stepWith`, and `runWith` implement communication,
   blocking, wakeups, and logical time independently of scheduling policy.
4. **Proof** — `System`, `Reachable`, `Invariant`, and `Refines` support unbounded
   safety proofs and refinement between abstraction levels.
5. **Bounded analysis** — `check` and executable traces provide fast feedback
   before investing in a universal proof.
6. **Composable services** — `Service` gives each extension local state, typed
   commands and events, plus an invariant-preservation contract. `Service.product`
   combines modules and their proofs. `Mutex.service` is the first instance.

## Recommended next modules

### Resource protocols

The first mutex service now establishes the module pattern. Add semaphores,
event flags, timers, device models, and wait sets using the same interface.
Each service should provide:

- a state fragment and commands;
- a pure transition function;
- a local well-formedness invariant;
- a preservation theorem;
- observable events for trace specifications.

Model priority inheritance and priority ceiling as replaceable mutex policies.
Then prove absence of unbounded priority inversion under explicit assumptions.

### Temporal contracts

Give tasks optional periods, deadlines, budgets, and criticality levels. Define
response-time and deadline properties over event traces. Connect executable
monitors to theorem statements, so a failed bounded check produces a trace while
a passed proof covers all reachable executions.

### Nondeterminism and model checking

The current system is deterministic. Real concurrency needs a relation
`State → State → Prop` or a finite successor function `State → List State`.
This enables exhaustive exploration of interrupt arrival order, equal-priority
interleavings, message loss, and fault injection. Partial-order reduction can
keep independent task interleavings tractable.

### Multicore and weak memory

Generalize a scheduling decision from one task to a set indexed by CPU. Add
affinity, migration, inter-processor interrupts, cache/coherence events, and an
explicit memory model. Keep sequential consistency as the first executable
profile, then refine toward architecture-specific models.

### Separation-style local reasoning

Split global state into owned resources and prove frame rules: a service changes
only the fragment it owns. This allows independently proved services to be
composed without reproving the entire kernel invariant.

### Capability security and information flow

Replace raw channel IDs with capabilities carrying authority. Prove isolation,
noninterference, and controlled declassification between applications. This is
especially useful for mixed-criticality and partitioned RTOS designs.

### Faults, recovery, and digital twins

Treat clock drift, dropped interrupts, task crashes, corrupted messages, and
hardware watchdogs as explicit environment actions. A live trace adapter could
map telemetry from a deployed RTOS into VKernel events and check runtime
conformance against the verified model.

### Refinement to implementation

Use `Refines` in stages:

```text
service specification
        ↓
abstract RTOS model
        ↓
platform-specific kernel model
        ↓
generated C/Rust or instrumented deployed kernel
```

At each arrow, prove that concrete steps preserve an observation relation. This
is more scalable than attempting one monolithic proof from services to machine
code.

## Design discipline

- Keep IDs, time, and queues abstract until computation requires a representation.
- Distinguish kernel guarantees from scheduler assumptions with explicit contracts.
- Make invalid configurations representable, then define and prove `WellFormed`.
- Pair every important `Bool` monitor with a corresponding `Prop` specification.
- Prefer local preservation lemmas; assemble them into global invariants.
- Keep traces chronological at API boundaries even if reverse lists are used internally.
