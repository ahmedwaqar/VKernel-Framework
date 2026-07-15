import VKernel.Core.Reachability
import VKernel.Core.Observation

/-!
# Forward simulation and refinement

One concrete step may correspond to zero or more abstract steps. This admits
stuttering and detailed implementations while keeping finite behavior explicit.
-/

namespace VKernel.Core

universe u₁ v₁ u₂ v₂ w

variable {AbstractState : Type u₁} {AbstractLabel : Type v₁}
variable {ConcreteState : Type u₂} {ConcreteLabel : Type v₂}

structure Refines
    (abstract : System AbstractState AbstractLabel)
    (concrete : System ConcreteState ConcreteLabel) where
  relation : AbstractState → ConcreteState → Prop
  initial : ∀ concreteState, concrete.Initial concreteState →
    ∃ abstractState, abstract.Initial abstractState ∧ relation abstractState concreteState
  step : ∀ abstractState concreteSource concreteLabel concreteTarget,
    relation abstractState concreteSource →
    concrete.Step concreteSource concreteLabel concreteTarget →
    ∃ abstractSteps abstractTarget,
      Execution abstract abstractState abstractSteps abstractTarget ∧
      relation abstractTarget concreteTarget

namespace Refines

variable {abstract : System AbstractState AbstractLabel}
variable {concrete : System ConcreteState ConcreteLabel}
variable {abstractStart : AbstractState}
variable {concreteStart concreteTarget : ConcreteState}
variable {concreteSteps : List (ConcreteLabel × ConcreteState)}

theorem execution (refinement : Refines abstract concrete)
    (related : refinement.relation abstractStart concreteStart)
    (run : Execution concrete concreteStart concreteSteps concreteTarget) :
    ∃ abstractSteps abstractTarget,
      Execution abstract abstractStart abstractSteps abstractTarget ∧
      refinement.relation abstractTarget concreteTarget := by
  induction run generalizing abstractStart with
  | nil => exact ⟨[], abstractStart, .nil abstractStart, related⟩
  | cons concreteStep rest ih =>
      obtain ⟨firstSteps, abstractMiddle, firstRun, middleRelated⟩ :=
        refinement.step _ _ _ _ related concreteStep
      obtain ⟨laterSteps, abstractTarget, laterRun, targetRelated⟩ :=
        ih middleRelated
      exact ⟨firstSteps ++ laterSteps, abstractTarget,
        firstRun.append laterRun, targetRelated⟩

theorem reachable (refinement : Refines abstract concrete)
    (concreteReachable : Reachable concrete concreteTarget) :
    ∃ abstractTarget,
      Reachable abstract abstractTarget ∧
      refinement.relation abstractTarget concreteTarget := by
  obtain ⟨concreteStart, concreteSteps, concreteInitial, concreteRun⟩ := concreteReachable
  obtain ⟨abstractStart, abstractInitial, related⟩ :=
    refinement.initial concreteStart concreteInitial
  obtain ⟨abstractSteps, abstractTarget, abstractRun, targetRelated⟩ :=
    refinement.execution related concreteRun
  exact ⟨abstractTarget,
    ⟨abstractStart, abstractSteps, abstractInitial, abstractRun⟩,
    targetRelated⟩

end Refines

variable {abstract : System AbstractState AbstractLabel}
variable {concrete : System ConcreteState ConcreteLabel}
variable {View : Type w}

/-- A refinement preserves an observation when related states expose equal views. -/
def PreservesObservation (refinement : Refines abstract concrete)
    (abstractView : Observation AbstractState View)
    (concreteView : Observation ConcreteState View) : Prop :=
  ∀ abstractState concreteState,
    refinement.relation abstractState concreteState →
    abstractView.observe abstractState = concreteView.observe concreteState

end VKernel.Core
