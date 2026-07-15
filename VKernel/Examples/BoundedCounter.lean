import VKernel.Module

/-!
# Standalone bounded counter

This example has no global environment or kernel. It demonstrates a local
invariant and an exhaustive executable implementation.
-/

namespace VKernel.Examples.BoundedCounter

open VKernel.Module

def limit : Nat := 3

inductive Input where
  | increment | reset | read
  deriving Repr, DecidableEq

inductive Output where
  | accepted | value (current : Nat)
  deriving Repr, DecidableEq

abbrev State := Fin (limit + 1)

def zero : State := ⟨0, by decide⟩

def next : State → Input → State × Output
  | state, .increment =>
      if h : state.val + 1 < limit + 1 then
        (⟨state.val + 1, h⟩, .accepted)
      else (state, .accepted)
  | _, .reset => (zero, .accepted)
  | state, .read => (state, .value state.val)

def specification : Component State Input Output where
  Initial state := state = zero
  Step source input target output := next source input = (target, output)

def WithinBound (state : State) : Prop := state.val < limit + 1

theorem next_within_bound {state : State} (_bounded : WithinBound state)
    (input : Input) : WithinBound (next state input).1 := by
  cases input with
  | increment =>
      simp only [next]
      split
      · assumption
      · exact state.isLt
  | reset => exact zero.isLt
  | read => exact state.isLt

def bounded : Contract specification WithinBound where
  initial state _initial := state.isLt
  preserved source input target output sourceBounded step := by
    have result := next_within_bound sourceBounded input
    have target_eq : target = (next source input).1 :=
      congrArg Prod.fst step.symm
    simpa [target_eq] using result

def executable : Implementation specification where
  initialStates := [zero]
  execute state input := [next state input]
  initial_sound state member := by simpa [specification] using member
  execute_sound source input target output member := by
    have equality : (target, output) = next source input := by
      simpa using member
    exact equality.symm

theorem executable_complete : executable.Complete := by
  constructor
  · intro state initial
    simp [executable, specification] at initial ⊢
    exact initial
  · intro source input target output step
    have equality : (target, output) = next source input := step.symm
    simpa [executable] using equality

end VKernel.Examples.BoundedCounter
