import VKernel.Core.Execution

/-!
# Valid traces

`Trace` packages an execution with its endpoints. It contains no mutable log in
the modeled state; the trace is evidence about an execution.
-/

namespace VKernel.Core

universe u v

variable {State : Type u} {Label : Type v}

structure Trace (system : System State Label) where
  start : State
  steps : List (Label × State)
  stop : State
  valid : Execution system start steps stop

namespace Trace

variable {system : System State Label}

def labels (trace : Trace system) : List Label := trace.steps.map Prod.fst

def visited (trace : Trace system) : List State :=
  trace.start :: trace.steps.map Prod.snd

@[simp] theorem visited_head (trace : Trace system) :
    trace.visited.head? = some trace.start := rfl

end Trace
end VKernel.Core
