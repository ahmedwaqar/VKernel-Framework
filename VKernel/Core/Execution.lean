import VKernel.Core.Transition

/-!
# Finite executions

An execution stores labels and successor states in chronological order.
-/

namespace VKernel.Core

universe u v

variable {State : Type u} {Label : Type v}

/-- The reflexive, finite closure of a system's labeled transition relation. -/
inductive Execution (system : System State Label) :
    State → List (Label × State) → State → Prop where
  | nil (state : State) : Execution system state [] state
  | cons {source next target : State} {label : Label}
      {suffix : List (Label × State)}
      (step : system.Step source label next)
      (rest : Execution system next suffix target) :
      Execution system source ((label, next) :: suffix) target

namespace Execution

theorem append {system : System State Label}
    {source middle target : State}
    {firstSteps secondSteps : List (Label × State)}
    (left : Execution system source firstSteps middle)
    (right : Execution system middle secondSteps target) :
    Execution system source (firstSteps ++ secondSteps) target := by
  induction left with
  | nil => exact right
  | cons step _ ih => exact .cons step (ih right)

theorem single {system : System State Label}
    {source target : State} {label : Label}
    (step : system.Step source label target) :
    Execution system source [(label, target)] target :=
  .cons step (.nil target)

end Execution
end VKernel.Core
