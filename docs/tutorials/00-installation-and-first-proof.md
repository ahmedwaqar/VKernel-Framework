# Installation and first proof

Applies to **VKernel 0.1.0**.

Install the Lean toolchain selected by `lean-toolchain`, then run:

```sh
lake update
lake build
```

Create a Lean file that imports `VKernel`, defines a `Core.System`, and applies
`Core.invariant_of_initial_and_step`. The smallest complete example is
`VKernel/Examples/Toggle.lean`; its theorem proves an invariant from an initial
case and a transition-preservation case.

Optional APIs use separate imports: `VKernel.Automation`,
`VKernel.Architecture`, `VKernel.Analysis`, `VKernel.Libraries`, and
`VKernel.CaseStudies.FreeRTOS`. This separation keeps the trusted modeling
foundation small and prevents an RTOS profile from changing core semantics.

## Create a separate project

Create a Lake project with `lake new my_rtos`, add VKernel to the project's
`lakefile.toml` as a Git dependency pinned to a release tag or commit, and run
`lake update`. During local development, a path dependency may be used instead.
Import `VKernel` from a source file and run `lake build`; do not copy VKernel
sources into the application project. Pinning is important because proofs and
documentation apply to the selected VKernel revision.

## First-proof contract

- **Goal:** prove a property of every reachable toggle state.
- **Boundary:** a two-state abstract machine; no scheduler or kernel is assumed.
- **Assumptions:** only the initial and step relations in the model.
- **Scenario:** execute the transitions in `VKernel.Examples.Toggle`.
- **Theorem:** `validState_invariant` is derived by invariant induction.
- **Expected result:** Lean closes the theorem with no additional axioms.

If setup or proof elaboration fails, see [troubleshooting](../troubleshooting.md).
