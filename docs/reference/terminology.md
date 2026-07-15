# Terminology map

VKernel uses established transition-system and formal-methods terminology.
Project-specific names are aliases or packages around these ideas.

| VKernel name | Established concept |
|---|---|
| `System` | labeled transition system with initial-state predicate |
| `Execution` | finite reflexive transitive execution/path |
| `Trace` | labeled execution trace with endpoints |
| `Reachable` | finite reachability from an initial state |
| `IsInvariant` | reachable-state safety invariant |
| `Observation` | abstraction/observation function |
| `Refines` | forward simulation with stuttering |
| `Generator` | sound executable successor generator |
| `ExhaustiveGenerator` | sound and complete finite successor generator |
| `Component` | input/output labeled state machine |
| `Protocol` | interface automaton / abstract state machine with preconditions |
| `Contract` | inductive invariant contract |
| `AssumeGuarantee` | assume/guarantee contract |
| `RelyGuarantee` | rely/guarantee interference contract |
| `Projection` | lawful lens/state projection |
| `Footprint` | read/write effect set |
| `ObservationalNoninterference` | observation-based noninterference |
| `TemporalIsolation` | admitted-demand/allocation guarantee |
| `AuthorityPreservation` | access-control/capability preservation |
| `FaultContainment` | fault-transition confinement to an observation boundary |
| `ProofReport` | explicit proof-search result and dependency report |

Names such as `VKernel`, `ProtocolInstance`, and the case-study profile names are
project packaging. They do not introduce new proof principles.
