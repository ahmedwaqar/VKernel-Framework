/-!
# Observations and observational equivalence
-/

namespace VKernel.Core

universe u v

/-- A state projection defining exactly what a property or client can observe. -/
structure Observation (State : Type u) (View : Type v) where
  observe : State → View

namespace Observation

variable {State : Type u} {View : Type v}

/-- Two states are equivalent to an observer when their projected views agree. -/
def Equivalent (observation : Observation State View) (left right : State) : Prop :=
  observation.observe left = observation.observe right

theorem equivalent_refl (observation : Observation State View) (state : State) :
    observation.Equivalent state state := rfl

theorem equivalent_symm (observation : Observation State View)
    {left right : State} (h : observation.Equivalent left right) :
    observation.Equivalent right left := h.symm

theorem equivalent_trans (observation : Observation State View)
    {first second third : State}
    (left : observation.Equivalent first second)
    (right : observation.Equivalent second third) :
    observation.Equivalent first third := left.trans right

end Observation
end VKernel.Core
