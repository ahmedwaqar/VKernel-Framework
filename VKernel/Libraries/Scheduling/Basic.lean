import VKernel.Module

/-! # Kernel-independent scheduling vocabulary -/

namespace VKernel.Libraries.Scheduling

universe u
variable {Id : Type u}

structure TaskDescription (Id : Type u) where
  identity : Id
  eligible : Bool
  priority : Nat
  deadline : Nat
  deriving Repr, DecidableEq

inductive Decision (Id : Type u) where
  | run (identity : Id)
  | idle
  deriving Repr, DecidableEq

structure PolicyState where
  cursor : Nat := 0
  deriving Repr, DecidableEq

def PolicyState.WellFormed (taskCount : Nat) (state : PolicyState) : Prop :=
  taskCount = 0 ∨ state.cursor < taskCount

structure FixedPriorityConfig where
  preemptive : Bool
  timeSlicing : Bool
  deriving Repr, DecidableEq

/-- Architecture- and policy-neutral baseline scheduler contract. -/
structure SchedulerContract (tasks : List (TaskDescription Id))
    (decision : Decision Id) (after : PolicyState) : Prop where
  selected_exists : ∀ identity, decision = .run identity →
    ∃ task ∈ tasks, task.identity = identity
  selected_eligible : ∀ identity, decision = .run identity →
    ∃ task ∈ tasks, task.identity = identity ∧ task.eligible = true
  idle_only_when_none : decision = .idle →
    ∀ task ∈ tasks, task.eligible = false
  policy_state_well_formed : after.WellFormed tasks.length

end VKernel.Libraries.Scheduling
