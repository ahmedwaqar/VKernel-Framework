import VKernel.Core.Refinement
import VKernel.Core.Invariant
import VKernel.Module.Component

/-! # Component refinement and substitutability -/

namespace VKernel.Module

universe u₁ v₁ w₁ u₂ v₂ w₂

variable {AbstractState : Type u₁} {AbstractInput : Type v₁}
variable {AbstractOutput : Type w₁}
variable {ConcreteState : Type u₂} {ConcreteInput : Type v₂}
variable {ConcreteOutput : Type w₂}

/-- Component refinement permits a concrete step to implement zero or more
abstract protocol steps, including stuttering implementation steps. -/
abbrev Refines
    (abstract : Component AbstractState AbstractInput AbstractOutput)
    (concrete : Component ConcreteState ConcreteInput ConcreteOutput) :=
  Core.Refines abstract.system concrete.system

/-- A client invariant proved at the abstract contract is reusable for a
refining implementation when the refinement relation transfers that property. -/
theorem invariant_of_refinement
    {abstract : Component AbstractState AbstractInput AbstractOutput}
    {concrete : Component ConcreteState ConcreteInput ConcreteOutput}
    (refinement : Refines abstract concrete)
    {abstractProperty : AbstractState → Prop}
    {concreteProperty : ConcreteState → Prop}
    (abstractInvariant : Core.IsInvariant abstract.system abstractProperty)
    (transfer : ∀ abstractState concreteState,
      refinement.relation abstractState concreteState →
      abstractProperty abstractState → concreteProperty concreteState) :
    Core.IsInvariant concrete.system concreteProperty := by
  intro concreteState concreteReachable
  obtain ⟨abstractState, abstractReachable, related⟩ :=
    refinement.reachable concreteReachable
  exact transfer abstractState concreteState related
    (abstractInvariant abstractState abstractReachable)

end VKernel.Module
