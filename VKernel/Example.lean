import VKernel.Properties

namespace VKernel.Example
open VKernel

inductive Message where
  | sample (value : Nat)
  | shutdown
  deriving Repr, DecidableEq

def producer : Task Message where
  id := 1
  priority := 10
  program := [.send 0 (.sample 42), .sleep 1, .send 0 .shutdown]

def consumer : Task Message where
  id := 2
  priority := 5
  program := [.receive 0, .receive 0]

def initial : State Message where
  tasks := [producer, consumer]
  channels := [{ id := 0, capacity := 2 }]

def result : State Message := run 12 initial

/-- The same kernel mechanism can be configured with a different policy. -/
def competition : State Message where
  tasks :=
    [{ id := 1, priority := 1, program := [.yield] },
     { id := 2, priority := 100, program := [.yield] }]

def priorityResult : State Message := runWith fixedPriority 1 competition
def idResult : State Message := runWith lowestIdFirst 1 competition

#eval result.now
#eval result.tasks.map fun task => (task.id, task.status, task.inbox)
#eval result.trace.reverse

example : initial.findChannel? 0 = some { id := 0, capacity := 2 } := by decide
example : UniqueIds initial := by
  simp [UniqueIds, initial, producer, consumer]
example : CapacitySafe initial := by simp [CapacitySafe, initial]

example : (result.findTask? 2).map (·.inbox) =
    some [.sample 42, .shutdown] := by native_decide

example : priorityResult.trace.reverse.head? = some (.yielded 2) := by native_decide
example : idResult.trace.reverse.head? = some (.yielded 1) := by native_decide

/-- A genuine unbounded proof: this applies to every state reachable after any
number of fixed-priority transitions, not merely the 12-step sample run. -/
example : (kernelSystem fixedPriority initial).Invariant
    (fun state => initial.now ≤ state.now) :=
  clock_never_goes_back fixedPriority initial

end VKernel.Example
