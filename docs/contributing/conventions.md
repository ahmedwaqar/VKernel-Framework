# Implementation conventions

## Dependency direction

- `VKernel.Core` contains only generic semantic and proof concepts.
- `VKernel.Module` may import only core modules.
- Optional libraries may import core and module APIs.
- Profiles and case studies may select libraries.
- Core modules never import optional libraries, profiles, case studies, or the
  exploratory legacy implementation.

## Definitions

- State transitions use chronological labels and successor states.
- Relational semantics is authoritative.
- Executable functions have explicit soundness theorems.
- Exhaustive-search claims additionally require completeness theorems.
- Assumptions appear in theorem statements or named contracts.
- Definitions use established formal-methods terminology.

## Proofs

- Release modules contain no proof placeholders.
- General semantic theorems live with their defining core abstraction.
- Library-specific theorems do not enter the core merely for convenience.
- A failed proof search remains an explicit Lean goal, never an assumption.
- Negative tests demonstrate rejection, incompleteness, or counterexamples.

## Public API

- `import VKernel` exposes stable generic APIs only.
- Optional libraries have separate umbrella imports.
- `VKernel.Legacy` is temporary and unstable.
- Every public definition receives a docstring and a minimal compiling example.
