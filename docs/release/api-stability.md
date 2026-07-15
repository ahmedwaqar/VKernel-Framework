# Initial stable API review

`import VKernel` exports only `VKernel.Core` and `VKernel.Module`. These
namespaces contain RTOS-independent semantics and standalone modeling APIs.

Automation, analysis, architecture declarations, RTOS libraries, profiles, and
case studies require explicit umbrella imports. None is imported by the core.
The exploratory prototype requires `VKernel.Legacy` and is outside the stable
compatibility promise.

Initial stable concepts are `Ref`, `System`, `Execution`, `Trace`, `Reachable`,
`IsInvariant`, `Observation`, `Refines`, executable generators, `Component`,
`Protocol`, `ProtocolInstance`, `Contract`, `Implementation`, footprints,
projections, composition, rely/guarantee, and scoped isolation predicates.

Future compatible evolution should add optional structures or theorems. A
change to transition meaning, trace chronology, refinement direction, or the
five-part component boundary requires a new major API review.
