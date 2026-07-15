# VKernel Framework Specification

Status: **Approved for implementation — 2026-07-14**

This specification defines the implementation baseline. The current Lean files
are an exploratory prototype and are not a stable API. Changes to an approved
requirement require a documented specification revision.

## 1. Purpose

VKernel is a Lean 4 framework for specifying RTOS kernel models and verifying
that they satisfy explicitly stated properties under explicitly stated
assumptions.

An RTOS kernel model may represent a complete kernel architecture or only the
kernel mechanisms relevant to a property. It is assembled from independently
defined components and protocols, such as task-state management, scheduling,
time, memory, synchronization, communication, interrupt handling, and protection.
The framework supports executable scenarios, bounded analysis, and Lean-checked
proofs of safety, isolation, functional, and temporal properties.

It supports one incremental workflow:

1. Define a component as a local state machine with typed inputs, outputs, and a
   contract.
2. Execute scenarios and prove local properties using only that contract.
3. Optionally connect components through compatible boundary protocols and prove
   properties of the composition.

A component must not require a complete kernel or RTOS model. A scheduler can be
defined from a set of task descriptions and produce a scheduling decision. A
filesystem can be defined from filesystem state plus abstract storage and
communication protocols. A kernel, server, driver, or test harness may later
provide those protocols.

VKernel is initially a modeling and verification framework, not a production
RTOS or a machine-code verifier.

## 2. Design requirements

### R1 — Auditable authoritative semantics

The transition semantics must be compact enough to review. Proofs reason about
these authoritative semantics. An emulator must either evaluate them directly
or use an executable function proved sound against them. Exhaustive exploration
also requires completeness: every specified finite successor is generated.

This permits relational specifications and executable implementations without
allowing them to disagree silently.

### R2 — Modular construction

Schedulers, synchronization services, filesystems, drivers, timers, fault
models, and analysis tools must have explicit interfaces. Adding a module must
not require changing unrelated module semantics or extending a central global
command enumeration.

The framework provides construction primitives, not mandatory implementations
of RTOS concepts. Mutexes, semaphores, channels, memory models, schedulers, and
drivers are user-defined protocol modules or optional library examples. Their
semantics must not be hardcoded into the core.

Dependencies are protocol-facing rather than implementation-facing. A module
depends on the smallest abstract interface it needs, never on a complete kernel,
driver, filesystem, or architecture profile. Concrete components are connected
only when building an executable scenario or system profile.

Every verified module declares:

- local state, commands, events, and permitted transitions;
- the state and observations it reads;
- the state it owns or may modify;
- assumptions about other modules and the environment;
- guarantees and invariants it preserves.

The minimum useful model is one state type, one input type, and one transition
relation or function. Ownership, timing, authority, interference analysis, and
composition features are added only when required by the property being proved.

### R3 — Explicit verification strength

The framework must distinguish:

- executable scenarios;
- bounded exploration and runtime monitoring;
- inductive safety proofs over all reachable states;
- refinement proofs between models;
- temporal or liveness proofs with explicit fairness and timing assumptions.

A test or bounded check must not be presented as an unbounded proof. A failed
bounded check must produce a trace of actions, decisions, environment steps,
and events.

### R4 — Controlled abstraction

Users model only details relevant to a property. Omitted behavior must appear as
an explicit assumption, environment transition, nondeterministic choice, or
refinement boundary.

### R5 — Extensibility and evolution

The framework must admit new RTOS features, model detail, and proof techniques
without redesigning the semantic core.

- Public contracts are separated from representations and proof helpers.
- Modules may own disjoint state or share state through an explicit protocol.
- Contracts and assumptions are named and versioned; incompatible changes make
  affected proofs visible.
- Proofs depend on the weakest sufficient interface.
- A detailed model may replace an abstract model through a refinement that
  preserves the observations and guarantees used by clients.
- The foundation supports later models of multicore execution, interrupts,
  faults, distributed nodes, and weak memory. Reuse of an earlier theorem
  requires a proof that the extension preserves its assumptions and observations.
- New analysis methods may be added while retaining the authoritative semantics.

Extensibility is not unrestricted plugin execution. Every extension remains
subject to the common module contract and proof obligations.

### R6 — Minimal but expressive footprint

The trusted framework core must contain only concepts required to define and
reason about state-transition systems and their composition. It must remain
small while being expressive enough to construct common and future RTOS models.

The core provides:

- typed identities and references to resource instances;
- local state fragments and derived observations;
- commands, labeled transitions, and events;
- protocols describing permitted behavior of referenced resources;
- ownership, authority, and read/write dependencies;
- module composition, traces, reachability, invariants, and refinement.

The core does not assign semantics such as “lock,” “signal,” “send,” “allocate,”
or “schedule.” A model author defines those operations as commands of a protocol
and defines their effects through transition rules. Optional libraries may
package common protocols, but proofs must identify which protocol contract they
use rather than relying on a privileged built-in meaning.

#### Core/library boundary

The project is divided into a minimal core and independently usable libraries.

The core contains only generic semantic and proof infrastructure. It must not
define RTOS-specific types such as `Mutex`, `Semaphore`, `Scheduler`, `PageTable`,
`Channel`, `FileSystem`, or `Driver`.

Libraries build those concepts from core references, protocols, transitions,
and proof rules. Expected libraries include:

- synchronization primitives;
- memory and address-space models;
- scheduling policies and scheduler contracts;
- communication and IPC protocols;
- timers and interrupt models;
- device, storage, and filesystem models;
- architecture profiles and verification analyses.

The dependency direction is one-way:

```text
Core ← libraries ← RTOS specifications and case studies
```

The core must never import a library. A library may depend on the core and may
depend on another library only through an explicit public contract. Users may
select, replace, or omit libraries when constructing an RTOS specification.

A reusable library should contain its protocol specification, optional
executable implementation, invariants, correspondence proofs, and documented
assumptions. It must not acquire special authority merely by being distributed
with VKernel.

### R7 — RTOS architecture neutrality

The framework must not assume a monolithic kernel or any other fixed RTOS
organization. An architecture is a composition of agents, state fragments,
resources, protection domains, communication paths, transitions, and trust
assumptions.

The same foundation must be able to describe:

- monolithic, microkernel, and hybrid systems;
- partitioned and separation kernels;
- library OS and unikernel-style systems;
- distributed or federated real-time systems.

The core must not assume one global kernel object, address space, privilege
hierarchy, IPC mechanism, or scheduler. “Kernel,” “server,” “driver,” and
“application” are profile-assigned roles, not fixed framework types.

Soundness remains architecture-relative. For example, a monolithic profile may
emphasize frame properties over shared privileged state, while a microkernel
profile may emphasize capability authority, IPC mediation, and server isolation.
Architecture-neutral theorems remain reusable; profile-specific assumptions must
be explicit.

### R8 — Lean-native proof automation and context management

The proof system must be implemented in Lean 4 and should discharge routine
verification obligations with minimal manual proof scripting. All generated
proofs are checked by the Lean kernel; automation must not introduce an
independent trusted proof engine.

Automation is not required to prove every valid property. Complex invariants,
temporal arguments, refinements, and architecture-specific proofs may require
human guidance. The framework must support Lean 4's ordinary interactive proving
workflow as a first-class path, not as an error or exceptional mode.

The system maintains an explicit Lean proof context containing applicable:

- module contracts and interface versions;
- assumptions and rely/guarantee conditions;
- state ownership and read/write footprints;
- invariants and preservation theorems;
- refinement and observational-equivalence theorems;
- previously proved facts and selected architecture-profile assumptions.

This context is stored as project source or generated project metadata that can
be reconstructed and validated by Lean. It must not rely on hidden conversational
state or silently add axioms.

Automation should:

- infer and apply frame rules for disjoint state;
- compose module-preservation theorems;
- perform routine reachability and invariant induction;
- discharge finite structural and decidable side conditions;
- reuse compatible contracts and refinement theorems;
- simplify goals using declared views, ownership, and protocol laws;
- produce counterexample traces for supported bounded decidable properties.

When a goal cannot be proved, the system must preserve the partial proof context
and return structured unresolved proof obligations. It should identify the
smallest known missing information, such as:

- an initial-state invariant;
- a transition-preservation lemma;
- a module assumption not established by the environment;
- a missing ownership or disjointness fact;
- an unspecified fairness, timing, or fault assumption;
- a refinement relation or observation mapping;
- a genuinely false goal accompanied by a bounded counterexample when available.

The system may ask the user to supply or select additional context, but it must
distinguish missing information from a failed proof search. It must never treat
an unproved obligation, timeout, or automation failure as evidence that a
property is false.

For each unresolved obligation, the user must be able to continue in Lean with:

- the exact theorem statement and remaining goals;
- all local hypotheses and explicitly selected assumptions;
- the definitions, contracts, and lemmas already used;
- any partially constructed proof term;
- standard Lean term proofs, tactics, simplification, induction, and case analysis;
- user-defined intermediate lemmas and library-specific tactics.

Interactive proofs may invoke automation again on subgoals. Once completed, the
result is an ordinary Lean theorem with the same trust and traceability rules as
an automatically generated proof. The framework must not require users to adopt
a separate proof language or external interactive prover.

Automation is extensible through Lean tactics, elaborators, attributes, and
domain-specific proof procedures supplied by libraries. Such extensions may
generate proof terms, but Lean's kernel checks the final result.

### R9 — Documentation and onboarding

The framework must include complete, versioned documentation that enables a new
Lean user or RTOS engineer to progress from installation to defining and proving
a new protocol.

Documentation must include:

- a concise conceptual model and glossary;
- installation, project creation, and first-proof tutorials;
- a reference for every stable core interface;
- guides for protocol, library, scheduler, and architecture-profile authors;
- proof-automation and missing-context diagnostics;
- worked examples that grow from a state machine to a composed RTOS profile;
- guidance on assumptions, abstraction, refinement, and proof strength;
- troubleshooting and migration notes.

Examples in the documentation must compile in continuous integration. Each
example states its goal, model boundary, assumptions, executable scenario,
theorem, and expected automation result. Documentation versions must correspond
to framework releases; outdated examples must not remain presented as current.

The recommended onboarding path is:

```text
transition system
  → referenced interface state machine
  → invariant proof
  → composed libraries
  → automated proof with missing-context feedback
  → RTOS architecture profile
  → refinement or noninterference case study
```

### R10 — Established terminology and foundations

The framework must be expressed using concepts established in operating systems,
real-time systems, formal methods, and interactive theorem proving. VKernel must
not introduce a new foundational logic, concurrency model, or proof notation
when a standard concept is sufficient.

The specification uses the following conventional concepts:

| VKernel wording | Established concept |
|---|---|
| Authoritative transition semantics | operational semantics / labeled transition system |
| Resource protocol | interface state machine / abstract data type with transition rules |
| Module assumptions and guarantees | assume/guarantee or rely/guarantee reasoning |
| Ownership and frame property | separation logic, frame conditions, and effect footprints |
| View | state projection / abstraction function |
| Observational equivalence | equivalence under a declared observation function |
| Invariant and reachability | transition-system induction and model checking |
| Refinement | simulation or data refinement between abstraction levels |
| Noninterference | established information-flow and state-interference reasoning |
| Proof context | local hypotheses, imported theorems, instances, and active assumptions |
| Proof obligation | an explicit Lean goal that remains to be discharged |
| Counterexample trace | a model-checking execution witnessing a property violation |
| Architecture profile | a system configuration with selected components and assumptions |
| Partitioning | allocation of resources and permitted flows between components |
| Isolation | enforced containment at a declared protection boundary |
| Independence | absence of undeclared behavioral dependencies or effects |
| Freedom from interference | safety claim that identified interference channels are prevented or controlled |

“Referenced resource protocol” is VKernel shorthand for an ordinary typed handle
to an instance governed by an interface state machine. It is not a new semantic
formalism. Likewise, diagnostic names such as `MissingInvariant` are tool output
categories for standard unresolved proof obligations, not new proof concepts.

Public documentation must use the established term first and may introduce a
short VKernel API name second. Any future proposal for a genuinely new concept
must document why existing terminology or theory is insufficient and must be
approved as a specification change before entering the core.

### R11 — Isolation and freedom from interference

The framework must support precise, scoped claims about component separation.
It must not use partitioning, isolation, independence, noninterference, or freedom
from interference as interchangeable terms.

- **Partitioning** defines how spatial, temporal, communication, and other
  resources are allocated and which cross-partition flows are permitted.
- **Separation** is a structural property, such as disjoint address ranges,
  disjoint owned state, or disjoint execution budgets.
- **Isolation** is a behavioral guarantee that transitions cannot cross a stated
  protection boundary except through permitted interactions.
- **Independence** means that a component has no undeclared read dependency or
  effect on another component. Any weaker form, such as independent scheduling
  but shared memory, must be named explicitly. This is behavioral independence;
  organizational or development-process independence is outside the semantic
  model and must be assessed separately when required by a safety process.
- **Noninterference** is an observation-based property: changes or actions in one
  domain do not alter the observations allowed to another domain. It is usually
  a relation between executions; a one-step frame theorem is only a sufficient
  special case for some state-isolation claims.
- **Freedom from interference** is a safety argument that all interference
  channels included in a declared model are absent, bounded, or mediated so that
  the protected component's guarantees remain true.
- **Fault containment** means faults originating in one containment region do
  not violate guarantees outside that region, subject to the declared fault model.

A partition declaration is not by itself evidence of isolation. An isolation or
freedom-from-interference claim requires enforcement semantics and proofs over
all relevant transitions.

Every such claim must identify:

- the components, partitions, or protection domains involved;
- the protected state, timing budget, service, or observation;
- permitted communication and shared-resource interactions;
- the scheduler, memory, hardware, and fault assumptions;
- the interference channels included and excluded from the model;
- the exact invariant, observational relation, or temporal property proved.

## 3. Initial non-goals

- Verifying arbitrary C, Rust, assembly, or machine code.
- Complete hardware, cache-coherence, or weak-memory semantics.
- Automatically proving arbitrary liveness properties.
- Claiming fidelity to a deployed RTOS without refinement or conformance evidence.
- Defining one universal scheduler-soundness policy.
- Providing a mandatory implementation or semantics for every RTOS service.

These are scope boundaries for the initial release, not permanent limitations.

## 4. Fundamental entities

### 4.1 Identities, references, agents, and roles

The core provides generic typed identities and references. A model defines
domain-specific reference types—for example, task, mutex, address-space, channel,
device, or inode references—without changing the core. Concrete executable
representations may be used, but proofs should avoid representation-dependent
assumptions.

A reference identifies a resource instance; its protocol defines what that
instance may do. The reference itself carries no hardcoded mutex, semaphore,
memory, or communication behavior.

An agent is a participant that can perform transitions: for example, a task,
kernel mechanism, server, interrupt source, device, remote node, or environment.
Roles, privilege, and protection domains are separate from identity. Therefore,
the same filesystem behavior may be assigned to a privileged subsystem in one
profile and an isolated server in another.

### 4.2 Resources and protocols

A resource is a referenced state fragment governed by a protocol. A protocol
defines:

- the resource's local state;
- commands available to clients;
- preconditions or authority required by each command;
- permitted state transitions and emitted events;
- local invariants and guarantees.

This single abstraction must be sufficient to define, without core changes:

- a mutex as ownership plus acquire/release transitions;
- a semaphore as a count plus wait/signal transitions;
- a channel as a queue or rendezvous state plus send/receive transitions;
- a memory model as locations, values, access events, and ordering rules;
- a timer as logical-time state plus arm/cancel/expire transitions;
- a scheduler as scheduling state plus decision transitions.

These examples demonstrate expressiveness; they are not core entities or fixed
semantics.

### 4.3 State and views

System state is composed from named fragments, such as:

- agent and task execution state;
- scheduling state;
- communication and synchronization state;
- subsystem-local state;
- device and environment state;
- logical time.

Ownership identifies authoritative state. A view is a derived observation made
available to a module or property. Observable events label transitions; traces
are sequences of labeled transitions and need not be stored inside system state.

### 4.4 Commands, actions, and events

A command requests module behavior. A system action identifies the agent and
command responsible for a transition. An event records an observable result.
Command and event types are local to modules and combined by composition.

### 4.5 Transition systems

The primary semantics is a labeled relation between states. It supports
nondeterminism needed for concurrency, interrupts, device completion, and faults.
A deterministic model is a restricted case of this relation.

The framework must provide:

- an initial-state predicate;
- labeled transition and finite-execution definitions;
- reachability;
- optional finite successor generation for execution and bounded exploration;
- soundness, and where exhaustive exploration is claimed, completeness, of the
  successor generator with respect to the relation.

### 4.6 Invariants and refinement

An invariant holds initially and is preserved by every allowed transition. The
framework exposes the induction rule:

```text
Initial states satisfy P
Every transition preserves P
────────────────────────────
Every reachable state satisfies P
```

A refinement relates abstract and concrete models and states which observations
and guarantees concrete behavior preserves.

## 5. Module contract

The default standalone component has the minimal interface:

```text
Component
  State
  Input
  Output
  initial : State → Prop
  step    : State → Input → State → Output → Prop
```

When composition or a property requires more information, the component may use
the extended module contract:

```text
Module
  LocalState
  Command
  Event
  initial       : Environment → LocalState → Prop
  enabled       : Environment → LocalState → Command → Prop
  step          : Environment → LocalState → Command → LocalState → Event → Prop
  reads         : dependency declaration
  writes        : effect declaration
  invariant     : Environment → LocalState → Prop
  assumptions   : Environment → Prop
  guarantees    : transition/property contract
```

The extended contract adds environment views, ownership,
footprints, assumptions, and guarantees. Users introduce those fields only when
needed; a standalone component is not forced to construct a global environment.

Independent modules compose through owned state. Modules sharing a resource
compose through an explicit protocol and compatible rely/guarantee contracts.
An executable module may additionally provide a finite successor generator with
the correspondence proofs required by R1.

### 5.1 References to interface state machines

A module may expose references to resource instances without exposing their
representation. Clients interact through the referenced protocol's commands and
observations. Two implementations may inhabit the same protocol contract and be
interchanged when they preserve the observations used by clients.

Conceptually:

```text
Reference Protocol
  Ref
  LocalState
  Command
  Event
  resolves      : GlobalState → Ref → LocalState → Prop
  step          : Ref → Command → GlobalState → GlobalState → Event → Prop
  invariant     : Ref → GlobalState → Prop
  frame         : transitions modify only the referenced resource footprint
```

The final Lean encoding may use lenses, indexed state, finite maps, or another
representation, but it must preserve this abstraction boundary.

## 6. Scheduler verification

A scheduler is a standalone component over task descriptions:

```text
task set + scheduler policy state → scheduling decision + next policy state
```

A baseline task description contains identity, eligibility, and execution state.
A policy adds only the fields it requires, such as priority, deadline, budget,
CPU affinity, or criticality mode. The scheduler does not depend on kernel state;
an RTOS profile supplies a projection from its task representation to the
scheduler's task description.

### 6.1 Baseline soundness

A scheduler is baseline-sound relative to its declared policy after proving:

1. **Selection validity:** every selected task exists.
2. **Eligibility:** every selected task is eligible for the selected execution
   resource.
3. **Idle validity:** idling satisfies the policy; a work-conserving policy may
   idle only when no task is eligible.
4. **Policy consistency:** every decision satisfies the declared policy relation.
5. **Frame property:** scheduler steps modify only their declared write footprint.
6. **Well-formedness preservation:** decisions preserve structural invariants,
   such as unique identity, queue validity, and single-resource ownership.

Policy-specific theorems are separate. Examples include maximal effective
priority, earliest deadline, round-robin order, CPU affinity, or mixed-criticality
mode rules.

Starvation freedom, deadline satisfaction, bounded response time, and fairness
are temporal contracts. They require explicit assumptions about arrivals,
execution budgets, interrupts, time, and fairness and are not implied by baseline
soundness.

## 7. Filesystem, storage, and optional integration

A filesystem is a standalone component over abstract service protocols. Its
minimal model contains filesystem state, filesystem commands, and a storage
protocol. It may optionally depend on abstract allocation, synchronization,
time, identity, or communication protocols. None of these dependencies requires
a kernel implementation.

A block-device driver is one possible provider of a storage protocol. An
in-memory device or test model can provide the same protocol when verifying the
filesystem alone. Kernel-specific interrupt, task-wakeup, DMA, or access-control
adapters are introduced only in a system profile that needs them.

The basic boundary is request/response communication:

```text
filesystem request → storage provider
filesystem response ← storage provider
```

Composition proves that a selected provider implements the protocol assumed by
the filesystem. Interference proofs are required only when components share
state, time, hardware, authority, or fault behavior.

### 7.1 Strict state isolation

A simple frame property can express strict preservation of a critical state
view. For `criticalView : GlobalState → View`, preservation by a driver step is:

```text
criticalView next = criticalView current
```

where `current → next` is that driver step. This proves that the step does not
alter the selected view; it is not a complete information-flow or temporal
noninterference theorem. General noninterference compares observations across
related executions as required by R11.

### 7.2 Permitted interference

Strict preservation is inappropriate for intended interactions, such as an I/O
completion waking its waiting task. Shared interactions use rely/guarantee
contracts:

- the environment transitions on which a module may rely;
- the transitions the module guarantees;
- permitted changes to shared observations;
- a joint invariant preserved under every allowed interleaving.

### 7.3 Initial case-study properties

The initial filesystem/driver case study must state and distinguish:

1. Filesystem metadata steps do not modify scheduler-owned state.
2. Scheduling steps do not modify filesystem metadata.
3. Disjoint filesystem and scheduler steps commute.
4. Completion handling wakes only a task waiting for the completed request.
5. The shared request/completion protocol preserves a joint invariant.
6. If DMA is included, DMA cannot modify kernel-owned memory outside an
   explicitly granted buffer.
7. If crash recovery is included, recovery establishes the declared filesystem
   consistency predicate from every allowed crash point.

Items 6 and 7 are conditional features and are not required unless selected for
the initial case-study scope.

## 8. Dependency and interference analysis

Each module supplies machine-checkable declared dependencies: read capabilities,
write capabilities, or resource footprints. Semantic frame proofs establish:

- changing state outside the read footprint does not change module behavior;
- a module transition does not change state outside the write footprint.

Generated tables and diagrams may summarize dependencies but do not replace
these proofs.

### 8.1 Interference channels

An interference analysis must consider every channel relevant to its claim:

- **spatial:** writes to another component's memory or owned state;
- **temporal:** CPU, lock, interrupt, bus, or device use that violates another
  component's timing or availability guarantee;
- **communication:** unauthorized messages, information flows, or malformed data;
- **control and synchronization:** unintended wakeups, priority changes,
  deadlocks, or shared-lock effects;
- **resource exhaustion:** depletion of memory, descriptors, queue capacity,
  execution budget, or other finite resources;
- **authority:** use or transfer of privileges and capabilities outside policy;
- **fault propagation:** errors, crashes, corrupt state, or recovery actions that
  escape their declared containment region;
- **shared platform:** DMA, caches, memory buses, interrupts, clocks, devices, or
  networks when represented by the selected platform model.

An analysis may exclude a channel only by stating the exclusion as an assumption
or abstraction boundary. For example, a sequentially consistent software model
cannot support claims about cache timing or weak-memory interference unless those
effects are added or discharged by a refinement to an adequate platform model.

### 8.2 Proof forms

The framework must support distinct proof forms rather than one generic
`isolated` predicate:

- frame theorems for spatial separation and bounded effects;
- observational equivalence for information-flow noninterference;
- resource and scheduling bounds for temporal isolation;
- protocol invariants for permitted communication;
- capability or access-control preservation for authority isolation;
- fault-transition closure for fault containment;
- rely/guarantee compatibility for controlled shared resources;
- refinement from an abstract partition model to its enforcement mechanism.

Composition is permitted only when the component guarantees satisfy the other
components' rely conditions and their joint invariant is preserved. Pairwise
disjointness alone is insufficient when components share time, hardware, or a
recovery mechanism.

### 8.3 Evidence report

For each isolation or freedom-from-interference claim, generated documentation
must report the protected property, permitted interactions, relied-on contracts,
covered interference channels, excluded channels, and platform assumptions. The
report must distinguish a proved theorem from an architectural claim that still
has unresolved proof obligations.

## 9. Proof trust and traceability

- Release verification modules must contain no `sorry` or equivalent placeholders.
- Theorem statements expose assumptions through arguments or named contracts.
- Executable decision procedures have soundness theorems.
- Exhaustive exploration claims also require completeness theorems.
- Refinements name the preserved observation relation.
- Case-study requirements map to theorem names and executable scenarios.
- Automatically selected assumptions and theorems are included in a proof
  report so the effective Lean proof context is reviewable.
- Cached or stored proof context is invalidated when a depended-on contract,
  assumption, theorem, or interface version changes.
- Unresolved obligations remain explicit Lean goals or typed verification
  obligations; they are never converted into implicit assumptions.

## 10. FreeRTOS expressiveness case study

FreeRTOS is the initial case study for evaluating whether the core and library
boundaries are expressive enough. It is a model built from generic VKernel
protocols, not a source of privileged core definitions.

The case study must pin the FreeRTOS version and configuration being modeled.
Features disabled by configuration are outside that model unless represented as
explicit alternatives.

### 10.1 Initial feature map

The first FreeRTOS profile should model:

| FreeRTOS concept | VKernel library construction |
|---|---|
| Task identity and lifecycle states | referenced task protocol |
| Ready, running, blocked, and suspended behavior | task-state transitions |
| Tick, delay, timeout, yield, and unblock | time and task protocols |
| Configurable fixed-priority scheduling | scheduling-policy library |
| Optional preemption and equal-priority time slicing | scheduler configuration |
| Queues and queue blocking | bounded communication protocol |
| Binary/counting semaphores and mutexes | synchronization protocols |
| Task and interrupt API contexts | agent roles and authority contracts |
| Static and dynamic object allocation | memory-management protocols |

Later layers may add task notifications, event groups, software timers, queue
sets, stream/message buffers, SMP/AMP scheduling, memory protection, and port
details. These remain libraries or profile extensions, never core constructors.

### 10.2 Expressiveness tests

The FreeRTOS case study succeeds only if it can be constructed without changing
the VKernel core and can state and prove representative properties such as:

1. Only eligible tasks are selected to run.
2. The scheduling decision satisfies the configured priority and time-slicing
   policy.
3. A blocked or suspended task is not selected until an allowed transition makes
   it ready.
4. Queue length stays within its configured bound.
5. Empty-queue receive and full-queue send follow the configured blocking and
   timeout rules.
6. Task-context and interrupt-context operations respect their distinct authority
   contracts and write footprints.
7. Allocated RTOS objects occupy valid, non-overlapping owned memory when the
   chosen allocator contract promises separation.
8. Replacing a queue, allocator, or scheduler implementation by a refinement does
   not invalidate clients that rely only on the unchanged protocol contract.

At least one intentionally invalid scheduler or API-context model must produce a
bounded counterexample and a readable trace. At least one incomplete proof must
demonstrate the missing-context workflow from R8.

### 10.3 Documentation role

The FreeRTOS profile is the primary end-to-end tutorial. It must explain which
parts are faithful to the pinned FreeRTOS configuration, which are abstractions,
and which properties are VKernel framework demonstrations rather than claims
about the production FreeRTOS implementation.

The case study should be checked against the official FreeRTOS documentation for
[task states](https://www.freertos.org/Documentation/02-Kernel/02-Kernel-features/01-Tasks-and-co-routines/02-Task-states),
[scheduling](https://www.freertos.org/Documentation/02-Kernel/02-Kernel-features/01-Tasks-and-co-routines/04-Task-scheduling),
[queues](https://www.freertos.org/Documentation/02-Kernel/02-Kernel-features/02-Queues-mutexes-and-semaphores/01-Queues),
and [memory management](https://www.freertos.org/Documentation/02-Kernel/02-Kernel-features/09-Memory-management/01-Memory-management),
plus the pinned kernel source revision where documentation is insufficient.

## 11. Initial release acceptance criteria

The initial release is accepted when:

1. Transition, trace, reachability, invariant, and refinement semantics are
   documented and implemented.
2. Modules compose without changing the semantic core.
3. A third-party-style module can be added without changing core transition or
   proof definitions.
4. Two scheduler policies instantiate the same scheduler contract.
5. One policy has baseline-soundness and policy-specific proofs.
6. A filesystem executes and proves local consistency using an abstract storage
   protocol without importing a kernel or driver implementation.
7. A separate integration profile connects the filesystem, storage provider, and
   optional kernel adapter through machine-checkable dependencies.
8. That profile proves one strict state-isolation frame property, one observational
   noninterference property, and one permitted shared interaction through a joint
   invariant.
9. A scheduler can be modeled from task descriptions and policy state without
   importing a kernel implementation.
10. Executable scenarios produce readable success and violation traces.
11. Verification modules build without proof placeholders.
12. Monolithic and microkernel profiles are assembled from the same fundamental
    entities without changing the semantic core.
13. Examples identify architecture-neutral theorems and profile-specific
    assumptions.
14. A refined module implementation can replace an abstract one without
    reproving clients that use only its unchanged contract.
15. Mutex, semaphore, communication-channel, and memory-model examples can be
    defined from generic references and protocols without adding constructors or
    behavior to the core.
16. Synchronization, memory, scheduling, communication, and storage libraries
    can be built, imported, and replaced independently; the core imports none of
    them.
17. Routine module-composition, frame, invariant, and reachability obligations
    are discharged by Lean-native automation in representative examples.
18. For an intentionally incomplete example, the proof assistant reports the
    missing assumption or lemma, preserves the outstanding goal, and succeeds
    after the required context is supplied.
19. Every automated success produces a Lean-checked proof and a reviewable list
    of the contracts and assumptions used.
20. A representative complex property can be completed interactively in Lean 4
    after automation leaves explicit subgoals, and the final theorem records no
    unproved obligations.
21. The documented onboarding path takes a clean user project through a custom
    referenced protocol and an automated invariant proof using compiling examples.
22. Stable interfaces have reference documentation, and every tutorial is
    compiled in continuous integration.
23. The pinned FreeRTOS case study covers the initial feature map, proves the
    representative properties above, and requires no core modification.
24. Every public core concept is mapped to established terminology, and API
    documentation distinguishes project-specific names from foundational ideas.
25. A two-partition example proves spatial isolation, temporal isolation under an
    explicit scheduler contract, and one permitted communication path as separate
    theorems rather than one undifferentiated isolation claim.
26. A fault-injection example proves containment for its declared fault model and
    reports hardware or fault channels excluded from that model.
27. Freedom-from-interference reports enumerate covered channels, permitted
    interactions, assumptions, and unresolved obligations.

## 12. Decisions required before implementation

1. Use fixed-priority preemptive scheduling as the first fully proved policy?
2. Use single-core sequential consistency for the initial release?
3. Model interrupts as explicit nondeterministic transitions initially?
4. Begin the driver model with queued block I/O and completion interrupts, or
   include DMA immediately?
5. Include filesystem crash recovery initially or defer it?
6. Keep production-code refinement outside the initial release?
7. Which FreeRTOS release and configuration should define the initial profile?
8. Should the first FreeRTOS profile cover only single-core task, scheduler,
   queue, synchronization, and allocation behavior before adding optional APIs?
