import VKernel.Module

/-! # Task versus interrupt API authority -/

namespace VKernel.CaseStudies.FreeRTOS

open VKernel.Module

inductive ExecutionContext where | task | interrupt
  deriving Repr, DecidableEq

inductive ApiOperation where
  | queueSend | queueReceive | queueReceiveBlocking
  | semaphoreGive | semaphoreTake | semaphoreTakeBlocking
  | allocate | delay
  deriving Repr, DecidableEq

def Allowed : ExecutionContext → ApiOperation → Prop
  | .task, _ => True
  | .interrupt, .queueSend => True
  | .interrupt, .queueReceive => True
  | .interrupt, .semaphoreGive => True
  | .interrupt, _ => False

inductive ApiResource where | queue | semaphore | allocator | clock
  deriving Repr, DecidableEq

def operationFootprint : ApiOperation → Footprint ApiResource
  | .queueSend | .queueReceive | .queueReceiveBlocking =>
      ⟨fun resource => resource = .queue, fun resource => resource = .queue⟩
  | .semaphoreGive | .semaphoreTake | .semaphoreTakeBlocking =>
      ⟨fun resource => resource = .semaphore, fun resource => resource = .semaphore⟩
  | .allocate =>
      ⟨fun resource => resource = .allocator, fun resource => resource = .allocator⟩
  | .delay =>
      ⟨fun resource => resource = .clock, fun resource => resource = .clock⟩

theorem interrupt_cannot_block_queue :
    ¬ Allowed .interrupt .queueReceiveBlocking := by simp [Allowed]

theorem interrupt_cannot_block_semaphore :
    ¬ Allowed .interrupt .semaphoreTakeBlocking := by simp [Allowed]

theorem interrupt_cannot_allocate : ¬ Allowed .interrupt .allocate := by simp [Allowed]

end VKernel.CaseStudies.FreeRTOS
