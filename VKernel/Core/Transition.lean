/-!
# Labeled transition systems

This file is the authoritative, RTOS-independent semantic foundation. A system
describes its initial states and the labeled steps it permits.
-/

namespace VKernel.Core

universe u v

/-- A labeled transition system with a predicate of permitted initial states. -/
structure System (State : Type u) (Label : Type v) where
  Initial : State → Prop
  Step : State → Label → State → Prop

namespace System

variable {State : Type u} {Label : Type v}

/-- A deterministic system has at most one result for a state and label. -/
def Deterministic (system : System State Label) : Prop :=
  ∀ {source label left right},
    system.Step source label left → system.Step source label right → left = right

/-- A label is enabled when it permits at least one successor. -/
def Enabled (system : System State Label) (state : State) (label : Label) : Prop :=
  ∃ next, system.Step state label next

end System
end VKernel.Core
