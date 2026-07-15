import VKernel.CaseStudies.FreeRTOS.Config
import VKernel.CaseStudies.FreeRTOS.Task
import VKernel.Module

/-! # FreeRTOS queue blocking/timeout adapter -/

namespace VKernel.CaseStudies.FreeRTOS

open VKernel.Module

universe u
variable {Message : Type u}

structure QueueState (Message : Type u) where
  items : List Message
  waiting : Option (TaskId × Nat) := none
  deriving Repr, DecidableEq

inductive QueueInput (Message : Type u) where
  | send (message : Message)
  | receive (task : TaskId) (deadline : Nat)
  | tick (now : Nat)

inductive QueueOutput (Message : Type u) where
  | sent | full | delivered (message : Message) | blocked | timedOut | unchanged

inductive QueueStep (capacity : Nat) : QueueState Message → QueueInput Message →
    QueueState Message → QueueOutput Message → Prop where
  | send (state) (message) (space : state.items.length < capacity) :
      QueueStep capacity state (.send message)
        { state with items := state.items ++ [message] } .sent
  | full (state) (message) (full : capacity ≤ state.items.length) :
      QueueStep capacity state (.send message) state .full
  | receive (state) (task) (deadline) (message) (rest)
      (items : state.items = message :: rest) :
      QueueStep capacity state (.receive task deadline)
        { items := rest, waiting := none } (.delivered message)
  | block (state) (task) (deadline) (empty : state.items = []) :
      QueueStep capacity state (.receive task deadline)
        { state with waiting := some (task, deadline) } .blocked
  | timeout (state) (task) (deadline) (now)
      (waiting : state.waiting = some (task, deadline)) (expired : deadline ≤ now) :
      QueueStep capacity state (.tick now) { state with waiting := none } .timedOut
  | wait (state) (task) (deadline) (now)
      (waiting : state.waiting = some (task, deadline)) (notExpired : now < deadline) :
      QueueStep capacity state (.tick now) state .unchanged
  | noWaiter (state) (now) (none : state.waiting = none) :
      QueueStep capacity state (.tick now) state .unchanged

def freeRTOSQueue (capacity : Nat) :
    Component (QueueState Message) (QueueInput Message) (QueueOutput Message) where
  Initial state := state.items = [] ∧ state.waiting = none
  Step := QueueStep capacity

def QueueWithinCapacity (capacity : Nat) (state : QueueState Message) : Prop :=
  state.items.length ≤ capacity

theorem freeRTOSQueue_preserves_bound (capacity : Nat) :
    Contract (freeRTOSQueue (Message := Message) capacity) (QueueWithinCapacity capacity) where
  initial state initial := by simp [QueueWithinCapacity, initial.1]
  preserved source input target output bounded step := by
    cases step with
    | send message space =>
        simp only [QueueWithinCapacity, List.length_append, List.length_singleton]
        exact Nat.succ_le_of_lt space
    | full => exact bounded
    | receive task deadline message rest items =>
        change rest.length ≤ capacity
        have smaller : rest.length ≤ source.items.length := by
          rw [items]
          simp
        exact Nat.le_trans smaller bounded
    | block => exact bounded
    | timeout => exact bounded
    | wait => exact bounded
    | noWaiter => exact bounded

end VKernel.CaseStudies.FreeRTOS
