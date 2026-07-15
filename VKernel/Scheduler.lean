import VKernel.Basic

/-!
# Scheduler policies

A scheduler selects an identity, not a task value. The kernel validates the
selection against its own state, keeping policy and mechanism separate.
-/

namespace VKernel

variable {Msg : Type}

structure Scheduler (Msg : Type) where
  name : String
  select : State Msg → Option TaskId

def Task.isReady (task : Task Msg) : Bool := task.status == .ready

def readyTasks (s : State Msg) : List (Task Msg) := s.tasks.filter (·.isReady)

/-- Static fixed-priority scheduling; list order resolves ties. -/
def fixedPriority : Scheduler Msg where
  name := "fixed-priority"
  select := fun s =>
    ((readyTasks s).foldl
      (fun best task =>
        match best with
        | none => some task
        | some current => if task.priority > current.priority then some task else best)
      none).map (·.id)

/-- A simple policy useful for testing policy-independent kernel properties. -/
def lowestIdFirst : Scheduler Msg where
  name := "lowest-id-first"
  select := fun s =>
    ((readyTasks s).foldl
      (fun best task =>
        match best with
        | none => some task
        | some current => if task.id < current.id then some task else best)
      none).map (·.id)

/-- Contract expected of scheduler modules: a returned identity names a ready
task. Kernel execution remains safe even for policies that violate it. -/
def Scheduler.Valid (scheduler : Scheduler Msg) : Prop :=
  ∀ s id, scheduler.select s = some id →
    ∃ task ∈ s.tasks, task.id = id ∧ task.status = .ready

end VKernel
