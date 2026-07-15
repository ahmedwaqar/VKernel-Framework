import VKernel.CaseStudies.FileSystem
import VKernel.CaseStudies.FileSystem.Integration.Driver
import VKernel.Libraries.Scheduling

/-! # Optional filesystem/scheduler/driver integration profile -/

namespace VKernel.CaseStudies.FileSystem.Integration

open VKernel.Module
open VKernel.CaseStudies.FileSystem

universe u
variable {Data : Type u}

structure WaitRequest where
  identity : Nat
  task : Nat
  block : BlockId
  deriving Repr, DecidableEq

inductive Phase where
  | idle
  | pending (request : WaitRequest)
  | completed (request : WaitRequest)
  deriving Repr, DecidableEq

structure State (Data : Type u) where
  filesystem : FileSystemState
  scheduler : VKernel.Libraries.Scheduling.PolicyState
  phase : Phase
  waiter : Option WaitRequest
  deriving Repr, DecidableEq

inductive Input (Data : Type u) where
  | filesystem (command : FileSystemInput Data)
  | schedule (next : VKernel.Libraries.Scheduling.PolicyState)
  | submit (request : WaitRequest)
  | driverCompletion (request : WaitRequest)
  | interruptCompletion (request : WaitRequest)
  | wake (request : WaitRequest)

inductive Output (Data : Type u) where
  | filesystem (result : FileSystemOutput Data)
  | scheduled | submitted | completionRecorded | woken (task : Nat) | ignored

inductive Step : State Data → Input Data → State Data → Output Data → Prop where
  | filesystem (source) (command) (nextFileSystem) (result)
      (step : FileSystemStep source.filesystem command nextFileSystem result) :
      Step source (.filesystem command)
        { source with filesystem := nextFileSystem } (.filesystem result)
  | schedule (source) (next) :
      Step source (.schedule next) { source with scheduler := next } .scheduled
  | submit (source) (request) (idle : source.phase = .idle)
      (noWaiter : source.waiter = none) :
      Step source (.submit request)
        { source with phase := .pending request, waiter := some request } .submitted
  | driverComplete (source) (request) (pending : source.phase = .pending request)
      (matching : source.waiter = some request) :
      Step source (.driverCompletion request)
        { source with phase := .completed request } .completionRecorded
  | interruptComplete (source) (request) (pending : source.phase = .pending request)
      (matching : source.waiter = some request) :
      Step source (.interruptCompletion request)
        { source with phase := .completed request } .completionRecorded
  | wake (source) (request) (completed : source.phase = .completed request)
      (matching : source.waiter = some request) :
      Step source (.wake request)
        { source with phase := .idle, waiter := none } (.woken request.task)
  | ignoredCompletion (source) (request) (different : source.phase ≠ .pending request) :
      Step source (.driverCompletion request) source .ignored

def initialState : State Data where
  filesystem := emptyFileSystem
  scheduler := { cursor := 0 }
  phase := .idle
  waiter := none

def system : Component (State Data) (Input Data) (Output Data) where
  Initial state := state = initialState
  Step := Step

def filesystemView : VKernel.Core.Observation (State Data) FileSystemState where
  observe := State.filesystem

def schedulerView :
    VKernel.Core.Observation (State Data) VKernel.Libraries.Scheduling.PolicyState where
  observe := State.scheduler

/-- The phase and waiter encode the shared request/completion protocol. -/
def JointInvariant (state : State Data) : Prop :=
  match state.phase with
  | .idle => state.waiter = none
  | .pending request => state.waiter = some request
  | .completed request => state.waiter = some request

end VKernel.CaseStudies.FileSystem.Integration
