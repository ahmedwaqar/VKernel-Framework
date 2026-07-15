# VKernel glossary

- **Component:** standalone state, input, output, initial predicate, and step
  relation.
- **Protocol:** a component interface with an advertised input precondition.
- **Contract:** assumptions or invariant-preservation guarantees attached to a
  component or protocol.
- **Execution:** a finite chronological sequence of allowed labeled steps.
- **Reachability:** existence of an initial state and finite execution to a
  state.
- **Invariant:** a property of every reachable state.
- **Refinement:** a simulation relating concrete behavior to permitted abstract
  behavior, including stuttering.
- **Footprint:** declared read and write effects; it does not itself grant
  authority.
- **Protection domain:** an architecture grouping; it does not itself prove
  isolation.
- **Noninterference:** preservation of a selected observation under explicitly
  scoped transitions and assumptions.
- **Unknown:** automation did not establish or refute the property. It is not a
  counterexample.
