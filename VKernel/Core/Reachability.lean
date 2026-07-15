import VKernel.Core.Trace

/-!
# Reachability
-/

namespace VKernel.Core

universe u v

variable {State : Type u} {Label : Type v}

/-- A state is reachable when a valid finite execution starts in an initial
state and ends there. -/
def Reachable (system : System State Label) (target : State) : Prop :=
  ∃ initial steps, system.Initial initial ∧ Execution system initial steps target

namespace Reachable

theorem initial {system : System State Label} {state : State}
    (h : system.Initial state) : Reachable system state :=
  ⟨state, [], h, .nil state⟩

theorem step {system : System State Label} {source target : State} {label : Label}
    (reachable : Reachable system source)
    (transition : system.Step source label target) : Reachable system target := by
  obtain ⟨initial, steps, initialState, execution⟩ := reachable
  exact ⟨initial, steps ++ [(label, target)], initialState,
    execution.append (Execution.single transition)⟩

theorem of_trace {system : System State Label} (trace : Trace system)
    (initial : system.Initial trace.start) : Reachable system trace.stop :=
  ⟨trace.start, trace.steps, initial, trace.valid⟩

end Reachable
end VKernel.Core
