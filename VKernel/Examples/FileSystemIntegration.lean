import VKernel.CaseStudies.FileSystem.Integration

/-! # Queued filesystem integration scenario -/

namespace VKernel.Examples.FileSystemIntegration

open VKernel.CaseStudies.FileSystem
open VKernel.CaseStudies.FileSystem.Integration

def request : WaitRequest := { identity := 10, task := 2, block := 7 }

def start : State Nat := initialState
def submitted : State Nat := { start with phase := .pending request, waiter := some request }
def completed : State Nat := { submitted with phase := .completed request }
def awakened : State Nat := { completed with phase := .idle, waiter := none }

example : Step start (.submit request) submitted .submitted := by
  apply Step.submit <;> rfl

example : Step submitted (.interruptCompletion request) completed .completionRecorded := by
  apply Step.interruptComplete <;> rfl

example : Step completed (.wake request) awakened (.woken 2) := by
  apply Step.wake <;> rfl

example : JointInvariant start := rfl
example : JointInvariant submitted := rfl
example : JointInvariant completed := rfl
example : JointInvariant awakened := rfl

def driverRequest : Request Nat where
  identity := 10
  task := 2
  operation := .write 7 42

def driverStart : DriverState Nat := ⟨[], []⟩
def driverQueued : DriverState Nat := ⟨[driverRequest], []⟩
def driverDone : DriverState Nat := ⟨[], [10]⟩

example : DriverStep driverStart (.submit driverRequest) driverQueued (.queued 10) := by
  simpa [driverStart, driverQueued, driverRequest] using
    (DriverStep.submit driverStart driverRequest)

example : DriverStep driverQueued .completeNext driverDone (.completion driverRequest) := by
  have step := DriverStep.complete driverQueued driverRequest [] (by
    simp [driverQueued])
  simpa [driverQueued, driverDone, driverRequest] using step

end VKernel.Examples.FileSystemIntegration
