# Requirement traceability

Status values are `complete`, `partial`, and `not started`. Evidence must be a
specific module, theorem, test, or document.

| Requirement | Status | Current evidence |
|---|---|---|
| R1 authoritative semantics | complete | `Core.System`, executions/traces, generators, implementation correspondence |
| R2 modular construction | complete | standalone components/protocols, composition, references, contracts, libraries |
| R3 verification strengths | complete | invariant, generator, refinement, interactive, and counterexample examples |
| R4 controlled abstraction | complete | observations, refinement, protocol-facing filesystem/integration boundaries |
| R5 extensibility/evolution | complete | stable/core/module/legacy split, refinement, API review, migration guide |
| R6 minimal core/libraries | complete | core/module boundaries and independently imported optional libraries |
| R7 architecture neutrality | complete | generic architecture API plus monolithic, microkernel, and partitioned profiles reusing libraries |
| R8 automation/interactive Lean | complete | attributes, proof tactics, obligations/reports, exploration, interactive fallback |
| R9 documentation | complete | versioned onboarding/tutorials, semantic API reference, protocol/library/profile author guides, troubleshooting, case studies, and CI docgen/import audit |
| R10 established terminology | complete | specification map, glossary, core docstrings, terminology reference |
| R11 isolation/interference | complete | separated spatial/temporal/communication/authority/fault proofs and scoped reports across M8/M9 |

## M1 evidence

| Capability | Evidence |
|---|---|
| Labeled semantics | `VKernel.Core.System` |
| Chronological finite execution | `VKernel.Core.Execution` |
| Trace | `VKernel.Core.Trace` |
| Reachability | `Reachable.initial`, `Reachable.step`, `Reachable.of_trace` |
| Invariant induction | `invariant_of_initial_and_step` |
| Typed references | `VKernel.Core.Ref` |
| Observation equivalence | `Observation.Equivalent` |
| Executable soundness | `Generator` and toggle `successors_sound` |
| Exhaustive completeness | `ExhaustiveGenerator` and toggle `successors_complete` |
| Incomplete generator negative test | `simulationOnly_is_not_complete` |
| Deterministic adapter | `System.ofFunction_deterministic` |
| Forward simulation | `Refines.execution` and `Refines.reachable` |
| Observation-preserving refinement | `refinement_preserves_mode` |

## M2 evidence

| Capability | Evidence |
|---|---|
| Five-part standalone model | `VKernel.Module.Component` type parameters plus `Initial` and `Step` |
| Preconditions and enabledness | `Protocol.Accepts`, `Protocol.Enabled`, `PreconditionsSufficient` |
| Typed protocol instance | `ProtocolInstance` with `Core.Ref` |
| Reference identity and separation | `InstanceStore.identity_preserved`, `local_state_separated` |
| Local invariant over executions | `Contract.execution`, `Contract.invariant` |
| Assumption/guarantee contract | `AssumeGuarantee` |
| Executable soundness/completeness | `Implementation`, `Implementation.Complete` |
| Contract-preserving refinement | `invariant_of_refinement` |
| Standalone bounded model | `VKernel.Examples.BoundedCounter` |
| Third-party protocol and two implementations | `ThirdParty.BinaryLatch` |

## M3 evidence

| Capability | Evidence |
|---|---|
| Read/write effects | `Footprint`, `Footprint.Disjoint` |
| Owned fragment | lawful `Projection` and `Projection.Frames` |
| Disjoint composition | `Component.product` |
| Frame rules | `product_left_frames`, `product_right_frames` |
| Composed invariant | `Contract.product` |
| Commuting independent updates | `independent_updates_commute` |
| Explicit shared protocol | `Examples.Composition.sharedCounter` |
| Rely/guarantee compatibility | `RelyGuarantee.Compatible`, `joint_invariant` |
| Architecture declarations | `Agent`, `Domain`, `Profile`, `PermittedFlow` |
| Distinct isolation claims | `SpatialFrame`, `ObservationalNoninterference`, `TemporalIsolation`, `AuthorityPreservation`, `FaultContainment` |
| Interference evidence | `ChannelEvidence`, `InterferenceReport` |
| Invalid footprint counterexample | `writer_reader_not_disjoint` |
| Partitioning negative theorem | `partition_declaration_alone_is_insufficient` |

## M4 evidence

| Capability | Evidence |
|---|---|
| Declaration registration | five tag attributes in `Automation.Attribute` |
| Reconstructible context | `Automation.Context`, `Entry`, schema compatibility |
| Structured missing information | `ObligationKind`, `Obligation` |
| Transparent outcome report | `ProofReport`, four-way `Outcome` |
| Automatic invariant | `Examples.Automation.stable_zero` |
| Automatic local contract | `Examples.Automation.local_zero` |
| Automatic frame | `Examples.Automation.local_product_frame` |
| Automatic composition | `Examples.Automation.automatic_composition` |
| Interactive intermediate lemma | `even_add_two`, `interactive_completion` |
| Bounded counterexample | `Analysis.boundedExplore` and automation example |
| Incomplete search is unknown | `Analysis.simulateCheck` and automation example |
| Kernel-checked successes | `Tests.AxiomAudit` plus ordinary Lean elaboration |

## M5 evidence

| Capability | Evidence |
|---|---|
| Bounded FIFO and invariant | `boundedFIFO`, `fifo_preserves_capacity` |
| Rendezvous | `rendezvous`, `RendezvousStep` |
| Request/response | `requestResponse`, correlated pending identities |
| Counting/binary semaphore | `countingSemaphore`, `binarySemaphore`, bound contract |
| Mutex | `mutex`, `MutexStep`, `owner_unique` |
| Logical time and timeout | `logicalClock`, `TimedOut`, `clock_monotone` |
| Delay/timer | `timer`, `timerTransition` |
| Regions and separation | `Region.Disjoint`, `disjoint_symmetric` |
| Ownership allocator | `allocator`, `update_other`, `allocation_owner_unique` |
| Task descriptions and decisions | `TaskDescription`, `Decision`, `PolicyState` |
| Fixed-priority policy | `FixedPriorityDecision`, `fixed_priority_selects_maximal` |
| Scheduler soundness | `SchedulerSoundness` and its projection theorems |
| Scheduler frame | `scheduler_touches_only_policy_state` |
| Second policy | `RoundRobinDecision` |
| Kernel-independent scheduler example | `VKernel.Examples.Scheduling` |

## M6 evidence

| Capability | Evidence |
|---|---|
| Pinned release/configuration | `FreeRTOS.kernelRelease`, `initialConfig`, decision 0001 |
| Explicit exclusions | `excludedFeatures`, FreeRTOS walkthrough fidelity boundary |
| Task lifecycle | `TaskStatus`, `Task`, `TaskStep`, `taskProtocol` |
| Delay/timeout/unblock | `delayUntil`, `wakeAt`, `unblock`, queue timeout adapter |
| Configured fixed priority | `schedulerConfig`, `configured_fixed_priority` |
| Eligible-only selection | `only_eligible_task_is_selected` |
| Blocked/suspended exclusion | `blocked_task_not_selected`, `suspended_task_not_selected` |
| Queue blocking and timeout | `freeRTOSQueue`, `QueueStep.block`, `QueueStep.timeout` |
| Queue bounds | `queue_length_is_bounded`, `blocking_and_timeout_queue_stays_bounded` |
| Synchronization/time/allocation | aliases in `FreeRTOS.Profile` |
| Task/ISR authority | `Allowed`, `operationFootprint`, authority theorems |
| Allocator separation | `allocator_updates_are_separated` |
| Invalid-model trace | `invalid_scheduler_has_readable_counterexample` |
| Interactive missing context | `interactive_priority_bound` |
| Documentation integration | `VKernel.Tests.Documentation`, including the installation tutorial's `Examples.FirstProof` |

## M7 evidence

| Capability | Evidence |
|---|---|
| Abstract storage protocol | `storageProtocol`, `StorageInput`, `StorageOutput` |
| In-memory provider | `inMemory`, `inMemory_complete` |
| Provider conformance | `Implementation.execute_sound`, `provider_step_substitutable` |
| Provider refinement boundary | `storageRefinement` |
| Filesystem state/commands | `FileSystemState`, `FileSystemInput`, `FileSystemStep` |
| Local consistency | `Consistent`, `fileSystem_consistent` |
| Optional protocol dependencies | `dependencies.optionalProtocols` |
| No implementation dependency | `no_implementation_dependency` |
| Executed standalone scenario | `VKernel.Examples.FileSystem` |
| Kernel/driver import exclusion | CI dependency check and imports under `CaseStudies/FileSystem` |

## M8 evidence

| Capability | Evidence |
|---|---|
| Queued driver | `queuedDriver`, `DriverStep.submit`, `DriverStep.complete` |
| Completion event | `DriverOutput.completion`, `Input.driverCompletion` |
| Interrupt adapter | `Input.interruptCompletion`, `Step.interruptComplete` |
| Wait/wakeup adapter | `Input.wake`, `Step.wake` |
| Explicit shared protocol state | `Phase`, `WaitRequest`, `JointInvariant` |
| Filesystem frames scheduler | `filesystem_step_frames_scheduler` |
| Scheduler frames filesystem | `scheduling_step_frames_filesystem` |
| Disjoint commutation | `disjoint_filesystem_scheduler_updates_commute` |
| Matching waiter wakeup | `completion_wakes_only_matching_waiter` |
| Joint invariant | `joint_request_completion_invariant` |
| Scoped noninterference | `scheduling_observational_noninterference` |
| Rely/guarantee compatibility | `shared_interaction_compatible` |
| Channel inventory/exclusions | `interferenceReport` |
| Executed integration scenario | `VKernel.Examples.FileSystemIntegration` |

## M9 evidence

| Capability | Evidence |
|---|---|
| Monolithic profile | `Profiles.Monolithic.profile` |
| Protocol-mediated microkernel | `Profiles.Microkernel.profile`, `server_interaction_is_protocol_mediated` |
| Two-partition profile | `Profiles.Partitioned.profile` |
| Spatial allocation/frame | `left_write_frames_right`, `right_write_frames_left` |
| Temporal scheduler contract | `temporal_partition_contract` |
| Permitted IPC | profile flow and `permitted_ipc_direction` |
| Authority preservation | `authority_preserved` |
| Bounded fault model | `bounded_fault_injection` |
| Containment region | `faultA_contained_from_right` |
| Scoped observation theorem | `right_local_noninterference` |
| Visible trust assumptions | `TrustAssumptions`, `profile_claims_require_trust` |
| Freedom-from-interference report | `freedomFromInterferenceReport` |
| Architecture-neutral theorem reuse | FIFO/semaphore contracts in all three profiles |
| Negative architecture claim | `declared_partitions_do_not_imply_noninterference` |
