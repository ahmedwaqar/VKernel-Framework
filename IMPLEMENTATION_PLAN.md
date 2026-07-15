# VKernel Implementation Plan

Status: **Completed**
Specification baseline: `SPECIFICATION.md`, approved 2026-07-14

## 1. Delivery strategy

Implementation proceeds from a small generic semantic core toward optional RTOS
libraries and case studies. Each milestone must compile, contain no proof
placeholders in release modules, and satisfy its exit gate before dependent work
begins.

The implementation follows one dependency direction:

```text
Core
  ↓
Module and proof infrastructure
  ↓
Optional RTOS libraries
  ↓
Architecture profiles and case studies
```

No core module may import an optional library. Standalone components must remain
usable without constructing a kernel or global RTOS model.

## 2. Treatment of the current prototype

The current files are exploratory and do not define the target API:

| Prototype | Decision |
|---|---|
| `Basic.lean` | Replace; it hardcodes task, channel, and event concepts |
| `Kernel.lean` | Replace with generic labeled transition semantics |
| `Logic.lean` | Reuse theorem ideas; generalize from deterministic functions to relations |
| `Module.lean` | Reuse product-composition ideas; redesign around the minimal component interface |
| `Scheduler.lean` | Move conceptually into an optional scheduling library |
| `Mutex.lean` | Move conceptually into an optional synchronization library |
| `Properties.lean` | Split into generic invariant machinery and library-specific properties |
| examples | Retain as regression references, then replace with new API examples |

During migration, prototype files remain buildable but are not imported by the
new public API. Once equivalent examples exist, they may be moved under a
clearly named `Legacy` namespace or removed in a separately reviewed change.

## 3. Target repository structure

```text
VKernel/
  Core/
    Identity.lean
    Transition.lean
    Execution.lean
    Trace.lean
    Reachability.lean
    Invariant.lean
    Observation.lean
    Refinement.lean
  Module/
    Component.lean
    Protocol.lean
    Reference.lean
    Contract.lean
    Footprint.lean
    Composition.lean
    Isolation.lean
  Architecture/
    Agent.lean
    Domain.lean
    Profile.lean
  Automation/
    Context.lean
    Attribute.lean
    Obligations.lean
    Frame.lean
    Invariant.lean
    Report.lean
  Analysis/
    Explore.lean
    Counterexample.lean
    Dependency.lean
    Interference.lean
  Libraries/
    Synchronization/
    Memory/
    Scheduling/
    Communication/
    Time/
    Storage/
    Profiles/
  CaseStudies/
    FreeRTOS/
    FileSystem/
    Partitioning/
  Examples/
  Tests/
docs/
  concepts/
  tutorials/
  how-to/
  reference/
  library-authors/
  case-studies/
```

`VKernel.lean` exports only stable core and module APIs. Optional libraries have
separate umbrella imports such as `VKernel.Libraries.Scheduling`.

## 4. Milestones

### M0 — Project and quality baseline

Deliverables:

- Record the approved specification version.
- Create the target directory skeleton and umbrella imports.
- Define naming, namespace, documentation, and theorem conventions.
- Add CI jobs for `lake build`, examples, tests, documentation snippets, and
  forbidden proof placeholders.
- Add an acceptance-criteria traceability table.
- Decide and pin the initial FreeRTOS release and configuration subset.

Recommended initial decisions:

- Lean 4 and the currently pinned compatible Mathlib release.
- Relational labeled semantics as authoritative.
- Single-core, sequentially consistent FreeRTOS profile first.
- Fixed-priority preemptive scheduling with configurable equal-priority time
  slicing as the first scheduling case.
- Explicit nondeterministic interrupt transitions.
- Queued block I/O before DMA and crash recovery.
- Production-code refinement outside the initial release.

Exit gate:

- Empty target modules compile.
- CI rejects `sorry`, `admit`, and unexpected axioms in release namespaces.
- Dependency-direction checks are active.
- Open configuration choices are recorded as explicit decisions.

### M1 — Generic semantic core

Implement:

- typed identities and generic references;
- labeled transition systems with an initial-state predicate;
- finite executions and chronological traces;
- reachability;
- invariant induction;
- observation functions and observational equivalence;
- simulation/data refinement;
- deterministic systems as a specialization;
- finite successor generators as an optional executable interface.

Required theorems:

- initial states are reachable;
- reachability is closed under a transition;
- invariant induction is sound;
- refinement maps reachable concrete executions to allowed abstract behavior;
- generated successors are sound;
- completeness is required and proved only for exhaustive exploration claims.

Tests and examples:

- toggle state machine;
- nondeterministic counter;
- one invariant proof;
- one refinement proof;
- one incomplete successor generator showing why completeness matters.

Exit gate:

- The core imports no RTOS-specific library.
- No definition mentions task, mutex, scheduler, channel, filesystem, or driver.
- R1, R3, and the semantic part of R6 have compiling evidence.

### M2 — Minimal components and interface state machines

Implement the standalone component API:

```text
State + Input → possible State + Output
```

Then add optional layers:

- interface state machines (protocols);
- typed references to protocol instances;
- preconditions and enabledness;
- assumptions, guarantees, and local invariants;
- executable implementations with semantic correspondence;
- protocol refinement and substitutability.

Required theorems:

- local invariant preservation across finite executions;
- implementation soundness against a protocol;
- client property reuse under a contract-preserving refinement;
- referenced instances preserve identity and local-state separation assumptions.

Examples:

- standalone bounded counter;
- user-defined binary latch protocol;
- two implementations of the same protocol;
- no global environment or kernel required.

Exit gate:

- A third-party-style protocol is definable without a core edit.
- The minimal component requires only state, input, output, initial, and step.
- R2 and the protocol portion of R6 are demonstrated.

### M3 — Ownership, composition, and interference foundations

Implement:

- read/write footprints;
- owned state fragments and projections;
- product composition for disjoint state;
- explicit shared-resource protocols;
- assume/guarantee and rely/guarantee compatibility;
- agents, roles, protection domains, and architecture profiles;
- separate predicates for spatial frames, observational noninterference,
  temporal isolation assumptions, authority preservation, and fault containment;
- interference-channel inventory and evidence reports.

Required theorems:

- disjoint steps preserve the other component's view;
- disjoint deterministic steps commute under stated conditions;
- product composition preserves conjunctions of local invariants;
- compatible rely/guarantee contracts preserve a joint invariant;
- partition declarations alone do not imply isolation;
- refinement preserves the declared isolation observation.

Examples:

- two independent counters;
- one explicitly shared counter with a protocol;
- two partitions with a permitted message path;
- deliberately invalid write footprint producing a counterexample.

Exit gate:

- Isolation claims are scoped by observation, channel, and assumptions.
- Composition does not require merging command types into the core.
- R7 and R11 have theorem-level examples.

### M4 — Lean-native automation and interactive fallback

Implement:

- Lean attributes for contracts, invariants, frame lemmas, refinements, and
  assumptions;
- proof-context indexing;
- tactics for invariant induction, frame conditions, product preservation, and
  routine decidable side conditions;
- structured unresolved proof obligations;
- proof reports listing selected assumptions and theorems;
- invalidation through ordinary Lean dependency recompilation plus metadata
  version checks;
- bounded exploration with readable counterexample traces;
- seamless fallback to ordinary Lean goals.

Required demonstrations:

- automatic local invariant proof;
- automatic composition proof;
- missing invariant reported as an explicit subgoal;
- user supplies an intermediate lemma interactively and completes the proof;
- timeout or `Unknown` is never reported as false;
- every success elaborates to a kernel-checked theorem.

Exit gate:

- R8 acceptance scenarios pass in editor-independent tests.
- Automation has deterministic diagnostics for the supported obligation classes.
- No external proof engine enters the trusted base.

### M5 — Foundational RTOS libraries

Build independent optional libraries from the generic APIs:

1. **Communication:** bounded FIFO, rendezvous, request/response.
2. **Synchronization:** binary/counting semaphore and mutex contracts.
3. **Time:** logical clock, timeout, delay, and timer protocols.
4. **Memory:** abstract regions, ownership, allocation contract, and a simple
   separated allocator.
5. **Scheduling:** task descriptions, decisions, policy state, and the baseline
   scheduler-soundness contract.

Scheduler policies:

- fixed-priority with configurable preemption and time slicing;
- a second policy, initially earliest-deadline-first or round robin.

Required scheduler proofs:

- selected identity exists;
- selected task is eligible;
- idle decisions satisfy the policy;
- decision satisfies the policy relation;
- policy state remains well formed;
- scheduler touches only policy state;
- fixed-priority selects a maximal eligible priority.

Exit gate:

- Every library imports core/module APIs but core imports none of the libraries.
- Scheduler examples use task descriptions only, with no kernel implementation.
- Mutex, semaphore, channel, and memory examples require no core changes.

### M6 — FreeRTOS expressiveness profile and onboarding documentation

Pin one FreeRTOS kernel release and an explicit configuration. Build the initial
profile from M5 libraries:

- task identities and Ready/Running/Blocked/Suspended states;
- tick, delay, timeout, yield, and unblock behavior;
- fixed-priority scheduling, preemption, and equal-priority time slicing;
- queues with blocking and timeout behavior;
- binary/counting semaphores and mutexes;
- task versus interrupt API authority;
- static and dynamic object allocation abstractions.

Proofs and analyses:

- only eligible tasks run;
- configured scheduling policy is respected;
- blocked and suspended tasks are not selected;
- queue bounds and blocking rules hold;
- task/ISR footprints are respected;
- allocator separation holds under its contract;
- one invalid scheduler or API-context model yields a readable counterexample;
- one proof pauses for missing context and is completed interactively.

Documentation delivered alongside the code:

- concepts and glossary;
- installation and first proof;
- standalone component tutorial;
- protocol/library author tutorial;
- scheduler tutorial;
- FreeRTOS profile walkthrough;
- automation and interactive-proof guide;
- generated stable API reference.

Exit gate:

- All documentation examples compile in CI.
- The FreeRTOS profile requires no core modification.
- Fidelity boundaries, configuration, abstractions, and source revision are
  documented.

### M7 — Standalone filesystem and storage protocols

Implement independently of any kernel:

- abstract block-storage request/response protocol;
- in-memory storage provider;
- minimal filesystem state and commands;
- local filesystem consistency invariant;
- optional allocation and synchronization protocol dependencies.

Required proofs:

- filesystem local consistency using only the storage contract;
- storage-provider conformance;
- provider substitution through refinement;
- filesystem imports no kernel or concrete driver implementation.

Exit gate:

- The filesystem runs and verifies against the in-memory provider.
- Its dependency report contains protocols, not implementation modules.

### M8 — Filesystem integration and interference case study

Add an optional integration profile containing:

- queued driver provider;
- completion events and optional interrupt adapter;
- optional task wait/wakeup adapter;
- scheduler and filesystem views;
- explicit shared request/completion state.

Required proofs:

- filesystem metadata steps frame scheduler-owned state;
- scheduling steps frame filesystem metadata;
- disjoint steps commute where claimed;
- completion wakes only the matching waiter when that adapter is present;
- joint request/completion invariant is preserved;
- one observational noninterference theorem;
- one rely/guarantee shared-interaction theorem;
- interference report lists excluded DMA, cache, weak-memory, and crash channels
  unless later modeled.

Exit gate:

- Standalone filesystem proofs remain unchanged.
- Integration assumptions are explicit and reviewable.
- No broad freedom-from-interference claim exceeds covered channels.

### M9 — Architecture and partitioning profiles

Build from the same libraries:

- monolithic profile;
- microkernel profile with protocol-mediated server interactions;
- two-partition profile with spatial allocation, temporal scheduler contract,
  and permitted IPC;
- bounded fault-injection model and containment region.

Required proofs:

- architecture-neutral library theorems are reused unchanged;
- profile-specific authority and trust assumptions are visible;
- spatial, temporal, communication, and fault-containment claims remain separate;
- freedom-from-interference report enumerates covered and excluded channels.

Exit gate:

- R7 and R11 acceptance criteria are satisfied across structurally different
  profiles without changing core semantics.

### M10 — Initial release hardening

Complete:

- all 27 acceptance criteria in `SPECIFICATION.md`;
- traceability from requirements to modules, theorems, tests, and documentation;
- API stability review and namespace cleanup;
- proof-assumption and axiom audit;
- dependency-boundary audit;
- documentation usability test from a clean checkout;
- performance baselines for compilation, automation, and bounded exploration;
- release notes and migration guide from the exploratory prototype.

Exit gate:

- Every acceptance criterion has direct evidence.
- `lake build` and all CI checks pass from a clean checkout.
- No required proof or documentation work remains.

## 5. Verification and testing policy

Each milestone uses four evidence levels:

1. **Type-level tests:** invalid compositions or references fail to elaborate.
2. **Executable tests:** successor generation and traces match expected examples.
3. **Theorem tests:** properties are proved without placeholders.
4. **Negative tests:** invalid models produce goals or counterexamples, not false
   success.

Release verification additionally audits:

- declared axioms and assumptions;
- `sorry`/`admit` usage;
- import direction;
- proof-report completeness;
- documentation compilation;
- bounded-exploration completeness claims.

## 6. Documentation policy

Documentation is delivered with each API, not deferred to the end. Every public
definition includes a short purpose, semantics, assumptions, and minimal example.
Every tutorial is executable Lean source included by CI.

The documentation ladder is:

```text
first transition system
  → standalone component
  → interface state machine and reference
  → local invariant
  → composed components
  → automation and interactive fallback
  → RTOS library
  → FreeRTOS profile
  → filesystem and interference case studies
```

## 7. Requirement traceability

| Requirement | Primary milestones |
|---|---|
| R1 authoritative semantics | M1, M2 |
| R2 modular construction | M2, M3, M5 |
| R3 verification strengths | M1, M4, M6 |
| R4 controlled abstraction | M2, M7, M8 |
| R5 evolution and refinement | M1, M2, M10 |
| R6 minimal core/libraries | M1, M2, M5 |
| R7 architecture neutrality | M3, M9 |
| R8 automation and interactive Lean | M4 |
| R9 documentation | all milestones; M6 integration gate |
| R10 established terminology | M0, documentation review |
| R11 isolation/interference | M3, M8, M9 |

## 8. Critical path

```text
M0 → M1 → M2 → M3 → M4
                    ├─→ M5 → M6
                    └─→ M7 → M8
                         M5 ─→ M9
M6 + M8 + M9 ─→ M10
```

M1–M4 establish the framework. M5–M9 validate expressiveness through independent
libraries and profiles. M10 is a completion audit, not a feature-development
milestone.

## 9. Principal risks and controls

| Risk | Control |
|---|---|
| Generic APIs become harder than direct modeling | Preserve the five-field standalone component and progressive contracts |
| Core absorbs RTOS concepts | Automated import-boundary checks and core vocabulary audit |
| Relational semantics is not executable | Optional finite successors with soundness/completeness contracts |
| Automation hides assumptions | Proof reports and explicit Lean goals |
| Automation is incomplete | First-class interactive Lean fallback |
| Composition causes proof explosion | Local invariants, frame rules, rely/guarantee contracts |
| Isolation claims exceed the model | Channel inventory and scoped evidence reports |
| FreeRTOS details distort the core | Implement only as optional libraries/profile |
| Filesystem becomes kernel-dependent | Verify first against abstract storage and in-memory provider |
| Documentation drifts | Compile all tutorial sources in CI |

## 10. First implementation increment

After approval of this plan, the first coding increment should include only:

1. M0 scaffolding and CI checks.
2. `Core.Transition`, `Core.Trace`, and `Core.Reachability`.
3. Generic reachability and invariant-induction theorems.
4. A toggle example and tutorial.

This increment deliberately introduces no task, scheduler, mutex, channel,
filesystem, or FreeRTOS concept. Its review determines whether the semantic core
is sufficiently small before later milestones depend on it.

## 11. Progress

### 2026-07-14 — First core increment

Completed:

- stable `VKernel` entry point separated from the exploratory `VKernel.Legacy`;
- generic labeled transition systems;
- chronological finite executions and traces;
- reachability and its initial/step rules;
- invariant induction;
- standalone toggle example and first tutorial;
- CI checks for examples, proof placeholders, and core-to-library imports.

Remaining before M0/M1 exit:

- complete the remaining M0 CI hardening around generated documentation.

### 2026-07-14 — M1 semantic core completed

Completed:

- typed references and observation functions;
- deterministic functional adapter;
- sound executable and exhaustive successor-generator contracts;
- formal negative example showing a sound generator can be incomplete;
- stuttering forward simulation over finite executions;
- reachable-state refinement theorem and observation preservation;
- initial scope decision, conventions, and requirement traceability documents.

### 2026-07-14 — M2 standalone component layer completed

Completed:

- minimal `Component` API with only model types, `Initial`, and relational `Step`;
- optional protocols with preconditions and enabledness;
- typed protocol instances and abstract state-store separation laws;
- local invariant and assumption/guarantee contracts;
- executable implementations with explicit soundness and completeness;
- stuttering component refinement and client-invariant reuse;
- standalone bounded-counter and third-party binary-latch examples, with two
  implementations of the latch protocol;
- author tutorial, CI boundary checks, and axiom-audit coverage.

M3 is the next feature milestone. M0 retains only documentation-generation
hardening that does not block the stable semantic or module APIs.

### 2026-07-14 — M3 composition and interference foundations completed

Completed:

- read/write footprints and lawful owned-state projections;
- disjoint product composition, frame rules, invariant preservation, and
  commutation of independent deterministic updates;
- explicit shared-resource protocols and rely/guarantee compatibility;
- generic agents, roles, protection domains, architecture profiles, and
  permitted flows;
- separate spatial, observational, temporal, authority, and fault-containment
  predicates;
- interference-channel inventories and scoped evidence reports;
- positive independent-counter/shared-protocol examples and theorem-level
  counterexamples for conflicting footprints and partition-only claims.

M4 is the next feature milestone.

### 2026-07-14 — M4 Lean-native automation completed

Completed:

- attributes for contracts, invariants, frames, refinements, and assumptions;
- explicit, versioned, reconstructible proof-context metadata;
- proof-producing tactics for invariants, contracts, products, frames, and
  decidable goals;
- structured unresolved obligations and reports listing selected context;
- ordinary Lean-goal fallback demonstrated with a user intermediate lemma;
- bounded exhaustive exploration with readable traces;
- sound-only simulation that reports absence of a result as `Unknown`;
- editor-independent examples and kernel axiom audits.

M5 foundational RTOS libraries are the next feature milestone.

### 2026-07-14 — M5 foundational RTOS libraries completed

Completed as independent optional libraries:

- bounded FIFO, rendezvous, and request/response communication protocols;
- binary/counting semaphores and mutex ownership protocols;
- logical clock, timeout, delay, and timer protocols;
- abstract regions, ownership, and a simple separated allocator;
- task descriptions, decisions, policy-local state, fixed-priority scheduling,
  and round-robin scheduling;
- scheduler proofs for selected identity existence, eligibility, idle behavior,
  policy satisfaction, policy-state well-formedness, state framing, and maximal
  eligible priority;
- kernel-independent library and scheduler examples and author documentation.

M6 FreeRTOS expressiveness profile and onboarding integration are next.

### 2026-07-14 — M6 FreeRTOS V11.3.0 profile completed

Completed:

- pinned `FreeRTOS-Kernel` V11.3.0 profile with explicit configuration and
  excluded fidelity boundaries;
- Ready/Running/Blocked/Suspended task lifecycle, delay, yield, resume, and
  unblock behavior;
- configured preemptive fixed-priority scheduling and time-slicing metadata;
- bounded queues plus a profile-local blocking and timeout adapter;
- synchronization, time, and allocation library integration;
- explicit task/ISR API authority and operation footprints;
- representative eligibility, policy, lifecycle, queue-bound, authority, and
  allocator-separation proofs;
- invalid blocked-task scheduling model with a readable bounded trace;
- interactive priority proof requiring caller-supplied configuration context;
- installation, glossary, author, scheduler, automation, stable-reference, and
  FreeRTOS walkthrough documentation with CI integration.

M7 standalone filesystem and storage protocols are next.

### 2026-07-14 — M7 standalone filesystem and storage completed

Completed independently of any kernel:

- abstract block-storage read/write request and response protocol;
- sound and complete executable in-memory provider;
- minimal filesystem metadata, create/read/write commands, and emitted storage
  requests;
- local uniqueness/consistency invariant and finite-execution invariant proof;
- provider semantic conformance and protocol refinement/substitution boundary;
- explicit dependency report containing required/optional protocols and no
  implementation modules;
- executable create/write example against the in-memory provider and case-study
  documentation.

M8 filesystem integration and interference analysis are next.

### 2026-07-14 — M8 filesystem integration and interference completed

Completed as an optional layer over the unchanged M7 filesystem:

- queued driver requests, ordered completions, and idle behavior;
- explicit driver and interrupt completion adapters and optional matching
  waiter wakeup;
- separate filesystem metadata and scheduler policy observations;
- shared idle/pending/completed request phase with a joint invariant;
- mutual frame theorems and commutation of disjoint record updates;
- matching-waiter wakeup theorem and invariant preservation;
- scheduling-scoped filesystem observational noninterference;
- driver/waiter rely/guarantee compatibility;
- interference report controlling request, completion, and interrupt channels
  while explicitly excluding DMA, cache, weak-memory, and crash channels;
- executable submit/completion/wakeup example and integration documentation.

M9 architecture and partitioning profiles are next.

### 2026-07-14 — M9 architecture and partitioning profiles completed

Completed from the same core and optional libraries:

- monolithic profile with direct in-domain interaction;
- microkernel profile with separated nucleus/client/server domains and declared
  request/reply protocols;
- two-partition profile with separate memory views, explicit A-to-B IPC,
  logical allocation budgets, authority policy, and bounded left-side faults;
- distinct spatial frame, temporal allocation, permitted communication,
  authority preservation, observational, and fault-containment proofs;
- explicit trust inputs for domain, server, scheduler, and fault assumptions;
- freedom-from-interference report covering modeled channels and excluding DMA,
  caches, weak memory, shared devices, and crashes;
- negative leaking profile proving declarations alone do not imply isolation;
- unchanged reuse of foundational communication and synchronization theorems
  across structurally different profiles.

M10 initial release hardening and the final acceptance audit are next.

### 2026-07-14 — M10 initial release hardening completed

Completed:

- direct evidence matrix for all 27 specification acceptance criteria;
- shared baseline scheduler contract instantiated by fixed-priority and
  round-robin policies;
- stable namespace/API review and legacy migration guide;
- release-wide axiom, placeholder, and dependency-direction audits;
- explicit unresolved-obligation fields in interference reports;
- clean-build documentation integration and unified `ReleaseAudit` target;
- terminology reference, release assumptions, release notes, and performance
  baselines;
- clean release-audit build using the pinned Lean and dependency manifests.

No initial-release milestone remains open. Deferred fidelity areas remain the
explicit exclusions recorded in the specification, decisions, and release
notes rather than unfinished acceptance work.
