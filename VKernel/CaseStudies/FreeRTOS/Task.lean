import VKernel.Module
import VKernel.Libraries.Scheduling
import VKernel.Libraries.Time

/-! # FreeRTOS task-lifecycle abstraction -/

namespace VKernel.CaseStudies.FreeRTOS

open VKernel.Module

abbrev TaskId := Nat

inductive TaskStatus where
  | ready | running | blocked | suspended
  deriving Repr, DecidableEq

structure Task where
  identity : TaskId
  status : TaskStatus
  priority : Nat
  deadline : Nat := 0
  wakeAt : Option Nat := none
  deriving Repr, DecidableEq

def Task.eligible (task : Task) : Bool :=
  task.status == .ready || task.status == .running

def Task.description (task : Task) :
    VKernel.Libraries.Scheduling.TaskDescription TaskId where
  identity := task.identity
  eligible := task.eligible
  priority := task.priority
  deadline := task.deadline

inductive TaskInput where
  | dispatch | yield | delayUntil (tick : Nat) | unblock | suspend | resume
  deriving Repr, DecidableEq

inductive TaskOutput where | dispatched | yielded | delayed | changed | denied
  deriving Repr, DecidableEq

inductive TaskStep : Task → TaskInput → Task → TaskOutput → Prop where
  | dispatch (task) (ready : task.status = .ready) :
      TaskStep task .dispatch { task with status := .running } .dispatched
  | yield (task) (running : task.status = .running) :
      TaskStep task .yield { task with status := .ready } .yielded
  | delay (task) (tick) (running : task.status = .running) :
      TaskStep task (.delayUntil tick)
        { task with status := .blocked, wakeAt := some tick } .delayed
  | unblock (task) (blocked : task.status = .blocked) :
      TaskStep task .unblock { task with status := .ready, wakeAt := none } .changed
  | suspend (task) :
      TaskStep task .suspend { task with status := .suspended } .changed
  | resume (task) (suspended : task.status = .suspended) :
      TaskStep task .resume { task with status := .ready } .changed

def taskProtocol (initial : Task) : Component Task TaskInput TaskOutput where
  Initial task := task = initial
  Step := TaskStep

@[simp] theorem blocked_not_eligible (task : Task) (blocked : task.status = .blocked) :
    task.eligible = false := by simp [Task.eligible, blocked]

@[simp] theorem suspended_not_eligible (task : Task)
    (suspended : task.status = .suspended) : task.eligible = false := by
  simp [Task.eligible, suspended]

theorem dispatch_requires_ready {source target : Task} {output : TaskOutput}
    (step : TaskStep source .dispatch target output) : source.status = .ready := by
  cases step
  assumption

end VKernel.CaseStudies.FreeRTOS
