import VKernel.Core

/-!
# Minimal standalone components

A component has exactly the model-specific ingredients required by the
framework: state, input, output, initial states, and an allowed step relation.
It has no kernel, environment, scheduler, or global-state dependency.
-/

namespace VKernel.Module

universe u v w

structure Component (State : Type u) (Input : Type v) (Output : Type w) where
  Initial : State → Prop
  Step : State → Input → State → Output → Prop

namespace Component

variable {State : Type u} {Input : Type v} {Output : Type w}

/-- View a component as the generic core system whose labels record both the
accepted input and produced output. -/
def system (component : Component State Input Output) :
    Core.System State (Input × Output) where
  Initial := component.Initial
  Step source label target := component.Step source label.1 target label.2

def Enabled (component : Component State Input Output)
    (state : State) (input : Input) : Prop :=
  ∃ target output, component.Step state input target output

def Deterministic (component : Component State Input Output) : Prop :=
  ∀ {source input leftState leftOutput rightState rightOutput},
    component.Step source input leftState leftOutput →
    component.Step source input rightState rightOutput →
    leftState = rightState ∧ leftOutput = rightOutput

end Component
end VKernel.Module
