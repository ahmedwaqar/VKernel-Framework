import VKernel.Module.Component

/-! # Executable implementations and semantic correspondence -/

namespace VKernel.Module

universe u v w

variable {State : Type u} {Input : Type v} {Output : Type w}

/-- A finite executable realization of a component. Nondeterministic choices
are returned as a list rather than being hidden in an arbitrary choice. -/
structure Implementation (specification : Component State Input Output) where
  initialStates : List State
  execute : State → Input → List (State × Output)
  initial_sound : ∀ state, state ∈ initialStates → specification.Initial state
  execute_sound : ∀ source input target output,
    (target, output) ∈ execute source input →
    specification.Step source input target output

namespace Implementation

def Complete {specification : Component State Input Output}
    (implementation : Implementation specification) : Prop :=
  (∀ state, specification.Initial state → state ∈ implementation.initialStates) ∧
  ∀ source input target output,
    specification.Step source input target output →
    (target, output) ∈ implementation.execute source input

theorem step_is_allowed {specification : Component State Input Output}
    (implementation : Implementation specification)
    {source : State} {input : Input} {target : State} {output : Output}
    (generated : (target, output) ∈ implementation.execute source input) :
    specification.Step source input target output :=
  implementation.execute_sound source input target output generated

end Implementation
end VKernel.Module
