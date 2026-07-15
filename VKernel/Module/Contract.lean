import VKernel.Core.Invariant
import VKernel.Module.Protocol

/-! # Local component contracts -/

namespace VKernel.Module

universe u v w

variable {State : Type u} {Input : Type v} {Output : Type w}

/-- Proof-carrying local invariant for one standalone component. -/
structure Contract (component : Component State Input Output)
    (property : State → Prop) : Prop where
  initial : ∀ state, component.Initial state → property state
  preserved : ∀ source input target output,
    property source → component.Step source input target output → property target

namespace Contract

theorem invariant {component : Component State Input Output}
    {property : State → Prop} (contract : Contract component property) :
    Core.IsInvariant component.system property :=
  Core.invariant_of_initial_and_step component.system property
    contract.initial (by
      intro source label target sourceProperty step
      exact contract.preserved source label.1 target label.2 sourceProperty step)

theorem execution {component : Component State Input Output}
    {property : State → Prop} (contract : Contract component property)
    {source target : State} {steps : List ((Input × Output) × State)}
    (run : Core.Execution component.system source steps target)
    (sourceProperty : property source) : property target := by
  induction run with
  | nil => exact sourceProperty
  | cons step _ ih =>
      exact ih (contract.preserved _ _ _ _ sourceProperty step)

end Contract

/-- Assumptions made about inputs and guarantees established by allowed steps. -/
structure AssumeGuarantee (component : Component State Input Output) where
  Assumption : State → Input → Prop
  Guarantee : State → Input → State → Output → Prop
  guaranteed : ∀ {source input target output},
    Assumption source input → component.Step source input target output →
    Guarantee source input target output

end VKernel.Module
