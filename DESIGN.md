# VKernel Framework Design

Status: **Draft for validation**

This document proposes an architecture satisfying `SPECIFICATION.md`. It avoids
committing to detailed Lean encodings until the semantic boundaries are approved.

## 1. Architectural principle

The framework separates four things that are often accidentally conflated:

```text
             specification relation
                      │
                      ▼
module command ──► state transition ──► event/observation
                      │
          executable implementation
                      │
                      ▼
             exploration and traces
```

Proofs refer to the specification relation. Emulation uses an executable
successor function. A soundness theorem connects the executable function to the
relation.

## 2. Proposed package structure

```text
VKernel/
  Core/
    Identity.lean       -- generic typed identities and references
    Transition.lean     -- deterministic and relational systems
    Reachability.lean   -- traces and reachable states
    Invariant.lean      -- induction and preservation
    Observation.lean    -- observational equivalence
  Module/
    Contract.lean       -- assume/guarantee module contract
    Protocol.lean       -- behavior of referenced resource instances
    Composition.lean    -- product and shared-resource composition
    Footprint.lean      -- reads, writes, ownership, frame rules
    Refinement.lean     -- abstract/concrete simulation
    Isolation.lean      -- scoped isolation and noninterference properties
  Architecture/         -- generic profile construction machinery
    Agent.lean          -- participants and roles
    Domain.lean         -- protection and trust domains
    Profile.lean        -- architecture wiring and assumptions
  Libraries/            -- optional packages built only from public contracts
    Synchronization/
      Mutex.lean
      Semaphore.lean
    Memory/
      Contract.lean
      Sequential.lean
    Scheduling/
      Contract.lean
      FixedPriority.lean
      EDF.lean
    Communication/
      Queue.lean
      Rendezvous.lean
    Time/
      Timer.lean
      Interrupt.lean
    Storage/
      BlockDevice.lean
      Driver.lean
      FileSystem.lean
      Crash.lean
    Profiles/
      Monolithic.lean
      Microkernel.lean
  Analysis/
    Explore.lean        -- bounded state exploration
    Monitor.lean
    Dependency.lean
    Counterexample.lean
    Interference.lean   -- channel inventory and freedom-from-interference reports
  Automation/
    Context.lean        -- Lean proof context: contracts, facts, and assumptions
    Obligations.lean    -- structured unresolved proof obligations
    Frame.lean          -- ownership and noninterference automation
    Invariant.lean      -- preservation and reachability automation
    Report.lean         -- assumptions and theorem-dependency reports
  CaseStudy/
    Scheduler.lean
    FileSystem.lean
    FreeRTOS/
      Config.lean
      Task.lean
      Scheduler.lean
      Queue.lean
      Memory.lean
      Properties.lean
      Counterexamples.lean
  docs/
    concepts/
    tutorials/
    how-to/
    reference/
    library-authors/
    case-studies/freertos/
```

The top-level `VKernel.lean` should export stable public APIs, not every internal
helper.

`Core/`, `Module/`, and generic `Architecture/` definitions form the semantic
foundation. `Libraries/` contains optional reusable packages. Mutex, semaphore,
memory, queue, scheduling, storage, and interrupt semantics are not privileged
core constructors.

Dependencies point outward only:

```text
Core + Module + generic Architecture
                  ↓
            optional libraries
                  ↓
       RTOS profiles and case studies
```

No foundation module may import an optional library. Cross-library dependencies
must use public contracts. Architecture profiles select protocols, assign their
instances to agents, and define how agents communicate.

## 3. Semantic core

### 3.1 Relational transition system

The primary semantics should be relational:

```lean
structure TransitionSystem (State Action : Type) where
  Initial : State → Prop
  Step : State → Action → State → Prop
```

Reasons:

- interrupts and concurrency are naturally nondeterministic;
- multiple valid scheduler tie-breaks can be represented;
- faults and device completion order need alternatives;
- liveness and refinement are clearer over labeled transitions.

### 3.2 Executable finite system

Execution requires finite successors:

```lean
structure ExecutableSystem (State Action : Type) extends
    TransitionSystem State Action where
  initialStates : List State
  successors : State → List (Action × State)
  successors_sound : ...
```

An additional `ExhaustiveSystem` contract supplies initial-state and successor
completeness. Completeness is not required for simulation-only adapters, but is
required for claims based on exhaustive bounded exploration.

### 3.3 Traces and reachability

A trace contains labeled transitions rather than only final states. This permits
properties such as “every I/O completion corresponds to a submitted request”
and produces useful counterexamples.

## 4. State ownership and observations

### 4.1 Typed resources

Each important state fragment receives a resource identity and owner. Examples:

```text
SchedulerState
TaskControlBlock taskId
KernelMemory regionId
FileSystemMetadata volumeId
DiskQueue deviceId
DMABuffer bufferId
InterruptLine irqId
```

Typed identities prevent accidentally using a task ID where a device ID is
expected.

### 4.2 Views

A `View Global Local` projects the state visible to a module. Views serve three
purposes:

- minimize dependencies;
- define observational equivalence;
- state frame and noninterference theorems.

The framework should not expose the full global state to every module transition.

### 4.3 Lenses or owned fragments

For independent state, a lens-like abstraction provides `get` and `set` plus
laws. Disjoint lenses yield generic commutativity and frame theorems.

Shared resources require an explicit protocol rather than pretending the lenses
are disjoint.

### 4.4 Partitioning and isolation

A partition model contains resource assignments, permitted flows, and enforcement
transitions. Isolation properties are separate predicates parameterized by a
protected observation or resource guarantee. The design does not expose one
unqualified `Isolated` theorem.

Spatial frame proofs, temporal service bounds, observational noninterference,
authority preservation, and fault containment remain distinct. A
`FreedomFromInterferenceReport` collects the theorems and assumptions covering
the interference channels selected for a safety argument; the report is not
itself a substitute for those proofs.

## 5. Module contract design

The contract is progressive. A user starts with a standalone state machine:

```text
local state + input
        ↓
possible next state + output
```

This form has no global kernel or environment dependency. Three optional layers
are added only when composition or the property requires them.

### Layer A — Operational interface

```text
local state + command + visible environment
                     ↓
      possible local state/event outcomes
```

### Layer B — Structural effects

- read footprint;
- write footprint;
- owned resources;
- capabilities required by each command.

### Layer C — Logical contract

- assumptions about visible environment and interference;
- local invariant;
- guarantees for each step;
- preservation theorem;
- optional progress guarantee.

Pure product composition is used when modules own disjoint state. A
rely/guarantee composition rule is used when they share resources.

### 5.1 Architecture profiles

An architecture profile is wiring and authority, not a second semantic core. It
assigns module instances to agents and protection domains, connects typed
communication endpoints, grants capabilities, and states trust assumptions.

For example, both profiles may reuse the same scheduling and filesystem service
specifications:

```text
Monolithic profile                 Microkernel profile
------------------                 -------------------
privileged kernel agent            privileged core agent
  scheduler                          scheduler mechanism
  filesystem                       filesystem server agent
  disk driver                      disk-driver server agent
direct internal calls              capability-mediated IPC
shared privileged state            isolated state + shared protocols
```

The differences appear in ownership, visibility, authority, communication
transitions, and interference assumptions. Reachability, invariant induction,
traces, refinement, and module contracts remain common.

This also permits hierarchical profiles: a separation kernel can host several
partitions, each of which contains a monolithic, microkernel, or library-style
guest model.

## 6. Scheduler design

### 6.1 Separation between mechanism and policy

The scheduling library is independent of a kernel implementation. A scheduling
policy receives task descriptions and policy state and proposes a decision. A
kernel profile may validate and apply that decision using its own context-switch
mechanism.

```text
Task descriptions
  eligible tasks
  effective priorities/deadlines
  CPU and policy state
            │
            ▼
      Scheduler.decide
            │
            ▼
      proposed decision
            │
 optional profile adapter validates
            ▼
      scheduling transition
```

This keeps scheduler proofs independent of communication, filesystem, driver,
and kernel representations.

### 6.2 Scheduler interface

Conceptually:

```lean
structure Scheduler where
  PolicyState : Type
  Decision : Type
  decide : SchedulingView → PolicyState → List (Decision × PolicyState)
  validDecision : SchedulingView → Decision → Prop
  policyRelation : SchedulingView → PolicyState → Decision → PolicyState → Prop
```

The scheduler soundness package contains proofs that every returned decision is
valid, policy state remains well formed, and the policy relation is satisfied.

### 6.3 Why the scheduler sees a view

The scheduler accepts only the task fields required by its policy. An RTOS
profile supplies a projection from its task representation. This dependency
inversion keeps the scheduling library reusable across kernel architectures.

## 7. Filesystem/storage design

### 7.1 Standalone filesystem model

The filesystem initially depends only on an abstract storage protocol:

```text
read request  → storage provider
read response ← storage provider
write request → storage provider
completion    ← storage provider
```

An in-memory provider supports standalone execution and local consistency proofs.
No kernel, interrupt controller, or concrete driver is required.

### 7.2 Optional integration profile

An integration case study may add:

- kernel task table and ready/waiting status;
- scheduler state;
- request identifiers and per-task wait relation;
- filesystem metadata and cached blocks;
- driver submission and completion queues;
- disk blocks;
- interrupt-pending state;
- optionally, DMA buffer ownership.

### 7.3 Legitimate interaction path

```text
filesystem submits request
          ↓
driver queues operation
          ↓
environment completes disk operation
          ↓
driver raises completion event/interrupt
          ↓
kernel wakes exactly the waiting task
```

The proof must allow this path while ruling out unrelated scheduler or kernel
state modifications.

### 7.4 Critical observations

Define several views rather than one vague “kernel state” view:

- scheduler policy state;
- runnable-task set;
- task identity/authority mapping;
- kernel-owned memory;
- filesystem consistency state;
- request/wait correspondence.

A driver may preserve some views exactly and change others only according to a
guarantee relation.

### 7.5 Interference proof strategy

1. Prove strict frame lemmas for disjoint state.
2. Prove scheduler and filesystem steps commute on disjoint fragments.
3. Specify the shared request-completion protocol.
4. Define a joint invariant linking requests, waiters, and completions.
5. Prove each kernel, filesystem, driver, interrupt, and environment transition
   preserves the joint invariant.
6. Lift preservation to every reachable interleaving.

## 8. Dependency reports

Dependencies should be represented as data so an analyzer can generate a table:

| Module | Reads | Writes | Assumes | Guarantees |
|---|---|---|---|---|
| Scheduler | eligibility, priority | scheduler policy state | valid task view | valid decision |
| Filesystem | metadata, cache, I/O API | metadata, cache, requests | buffer ownership | metadata invariant |
| Driver | request queue, device | queue, device, IRQ, optional DMA | valid request | bounded declared effects |
| Kernel I/O | completion queue, waiters | task status, completion queue | completion authenticity | wakes matching waiter |

The report helps review the model but does not replace the semantic proofs.

## 9. Proof workflow

### 9.1 Lean-native proof context

Proof automation operates over an explicit `ProofContext`, assembled from
imports, architecture-profile selections, module instances, and Lean attributes.
It indexes contracts, invariants, footprints, refinement maps, and preservation
lemmas. The context is serializable as Lean declarations or generated project
metadata and is revalidated when loaded.

Automation follows a bounded, explainable pipeline:

```text
verification goal
       ↓
normalize views and transitions
       ↓
select compatible contracts and invariants
       ↓
apply composition, frame, and induction rules
       ↓
discharge decidable side conditions
       ↓
Lean proof term or structured unresolved proof obligations
```

If the pipeline stops, it reports both the remaining Lean goal and a typed
diagnosis such as `MissingInvariant`, `MissingFrame`, `UnmetAssumption`,
`MissingFairness`, or `Unknown`. `Unknown` means proof search was insufficient;
it does not mean the proposition is false.

These names classify standard Lean proof obligations for diagnostics. They do
not define a new proof logic or replace Lean goals.

Interactive requests for additional context are generated from these obligations.
User-supplied context becomes an explicit declaration or assumption in the
project and appears in the proof report. No conversational answer is trusted
unless represented in Lean.

Library authors may register specialized automation through Lean metaprogramming
and attributes. Generated terms are always elaborated and checked by Lean's
kernel.

### 9.2 Interactive Lean fallback

Unresolved obligations remain ordinary Lean goals. The editor presents the local
context, selected assumptions, relevant contracts, and automation trace. Users
continue with standard Lean terms and tactics, introduce intermediate lemmas, or
invoke library-specific automation on individual subgoals.

The workflow is iterative:

```text
automation
   ↓
remaining Lean goals
   ↓
interactive proof and intermediate lemmas
   ↓
automation on simpler subgoals
   ↓
kernel-checked theorem
```

No translation to another proof language occurs, and no distinction remains in
the final theorem between manually written and generated proof terms.

### 9.3 Component workflows

For a new scheduler:

1. Select or define the scheduling view.
2. State eligibility and policy relations.
3. Implement the decision function or successor enumeration.
4. Prove executable soundness against the relation.
5. Prove baseline scheduler obligations.
6. Prove policy-specific safety.
7. Add temporal assumptions and prove temporal properties separately.
8. Run bounded exploration to obtain counterexamples during development.

For a filesystem:

1. List required kernel services and resources.
2. Define its restricted view and write footprint.
3. Model driver and environment actions explicitly.
4. State filesystem-local and joint kernel/filesystem invariants.
5. Prove strict frames for unrelated kernel state.
6. Prove rely/guarantee compatibility for shared I/O state.
7. Prove invariant preservation over every interleaving.
8. Optionally refine the abstract device/filesystem toward implementation code.

## 10. Proposed implementation stages

No stage starts until this design is validated.

### Stage 1 — Semantic foundation

Relational transitions, labeled traces, reachability, invariants, executable
successors, soundness bridges, and optional completeness contracts.

### Stage 2 — Ownership and composition

Views, owned fragments, footprints, frame rules, product composition, and
rely/guarantee contracts.

### Stage 3 — Proof automation

Proof-context indexing, contract selection, frame and invariant tactics,
structured unresolved obligations, context invalidation, and proof reports.

### Stage 4 — Scheduler case study

Single-core fixed-priority scheduling, baseline soundness, maximal-priority
selection, and bounded trace exploration. Then a second scheduler demonstrates
replacement without changing the kernel core.

### Stage 5 — FreeRTOS expressiveness and documentation

A pinned single-core FreeRTOS configuration assembled from task, time,
scheduling, synchronization, communication, and memory libraries. Its compiling
tutorials exercise proof automation, missing-context diagnostics, successful
proofs, and counterexample traces.

### Stage 6 — Filesystem interference case study

Minimal block I/O, filesystem metadata, driver completion, interrupt/wakeup,
dependency report, spatial frame, observational noninterference, and
joint-invariant proofs.

### Stage 7 — Advanced verification

Crashes, DMA, temporal contracts, multicore, weak memory, partial-order
reduction, and refinement/conformance adapters.

## 11. Design decisions requested

Please validate or change these proposed defaults:

1. Relational nondeterministic semantics is primary; executable semantics is
   proved sound against it and complete when exhaustive exploration is claimed.
2. The initial release is single-core and sequentially consistent.
3. Fixed-priority preemptive scheduling is the first fully proved scheduler.
4. The filesystem case study initially models queued block I/O, completion
   interrupts, and task wakeup; DMA and crash recovery follow afterward.
5. Strict separation is used for independent state and rely/guarantee reasoning
   for legitimate shared interactions.
6. Production-code refinement remains an explicit future boundary, not a first
   milestone claim.
7. A pinned FreeRTOS release and explicit `FreeRTOSConfig` subset define the
   initial expressiveness profile.
8. The first FreeRTOS layer covers tasks, scheduling, queues, synchronization,
   timeouts, task/ISR contexts, and allocation before optional APIs and multicore.
