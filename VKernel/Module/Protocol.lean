import VKernel.Module.Component

/-! # Interface state machines -/

namespace VKernel.Module

universe u v w

/-- An optional interface layer. `Accepts` states the advertised precondition;
`step_accepts` prevents the transition relation from silently accepting more.
-/
structure Protocol (State : Type u) (Input : Type v) (Output : Type w)
    extends Component State Input Output where
  Accepts : State → Input → Prop
  step_accepts : ∀ {source input target output},
    Step source input target output → Accepts source input

namespace Protocol

variable {State : Type u} {Input : Type v} {Output : Type w}

def Enabled (protocol : Protocol State Input Output)
    (state : State) (input : Input) : Prop :=
  protocol.toComponent.Enabled state input

def PreconditionsSufficient (protocol : Protocol State Input Output) : Prop :=
  ∀ state input, protocol.Accepts state input → protocol.Enabled state input

end Protocol

namespace Component

variable {State : Type u} {Input : Type v} {Output : Type w}

/-- Lift a component into a protocol whose accepted inputs are exactly its
enabled inputs. This is useful when adding typed references to an existing
library component without changing that component's semantics. -/
def toProtocol (component : Component State Input Output) : Protocol State Input Output where
  toComponent := component
  Accepts := component.Enabled
  step_accepts := by
    intro source input target output step
    exact ⟨target, output, step⟩

end Component
end VKernel.Module
