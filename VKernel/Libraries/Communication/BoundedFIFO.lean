import VKernel.Module

/-! # Bounded FIFO protocol -/

namespace VKernel.Libraries.Communication

open VKernel.Module

universe u

variable {Message : Type u}

inductive FIFOInput (Message : Type u) where
  | send (message : Message)
  | receive

inductive FIFOOutput (Message : Type u) where
  | accepted
  | rejected
  | delivered (message : Message)
  | empty

def fifoTransition (capacity : Nat) :
    List Message → FIFOInput Message → List Message × FIFOOutput Message
  | queue, .send message =>
      if queue.length < capacity then
        (queue ++ [message], .accepted)
      else (queue, .rejected)
  | [], .receive => ([], .empty)
  | message :: rest, .receive => (rest, .delivered message)

def boundedFIFO (capacity : Nat) :
    Component (List Message) (FIFOInput Message) (FIFOOutput Message) where
  Initial queue := queue = []
  Step source input target output :=
    fifoTransition capacity source input = (target, output)

def WithinCapacity (capacity : Nat) (queue : List Message) : Prop :=
  queue.length ≤ capacity

theorem fifo_preserves_capacity (capacity : Nat) :
    Contract (boundedFIFO (Message := Message) capacity) (WithinCapacity capacity) where
  initial queue initial := by
    subst queue
    exact Nat.zero_le capacity
  preserved source input target output bounded step := by
    have targetEq : target = (fifoTransition capacity source input).1 :=
      congrArg Prod.fst step.symm
    subst target
    cases input with
    | send message =>
        simp only [fifoTransition]
        split
        · simp only [WithinCapacity, List.length_append, List.length_singleton]
          omega
        · exact bounded
    | receive =>
        cases source with
        | nil => exact bounded
        | cons head tail =>
            simp only [fifoTransition]
            change tail.length ≤ capacity
            have smaller : tail.length ≤ (head :: tail).length := by simp
            exact Nat.le_trans smaller bounded

end VKernel.Libraries.Communication
