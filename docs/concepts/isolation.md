# Isolation claims in VKernel

VKernel does not use “isolation” as a single undifferentiated property. A model
must state the protected observation, relevant transitions or channels, and the
assumptions under which the claim holds.

- `SpatialFrame` says transitions without write authority preserve a selected
  state projection.
- `ObservationalNoninterference` says indistinguishable source states remain
  indistinguishable after corresponding steps.
- `TemporalIsolation` relates admitted demand to a stated allocation guarantee.
- `AuthorityPreservation` prevents a transition from creating an authority that
  was absent in its source state.
- `FaultContainment` says designated fault steps preserve an outside view.

`Architecture.Profile` records domains and permitted communication flows. These
are architecture declarations, not proofs. `Analysis.InterferenceReport` records
the claim scope, assumptions, channel dispositions, and evidence separately.

The deliberately leaking model in `VKernel/Examples/Composition.lean` proves
that a partition declaration alone is insufficient for observational
noninterference.
