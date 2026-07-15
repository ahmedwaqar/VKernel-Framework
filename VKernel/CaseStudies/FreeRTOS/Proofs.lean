import VKernel.CaseStudies.FreeRTOS.Profile
import VKernel.Automation

/-! # Representative FreeRTOS profile proofs -/

namespace VKernel.CaseStudies.FreeRTOS

open VKernel.Core VKernel.Module VKernel.Automation
open VKernel.Libraries

def worker : Task :=
  { identity := 1, status := .ready, priority := 2, deadline := 20 }

def controller : Task :=
  { identity := 2, status := .ready, priority := 6, deadline := 10 }

def waiting : Task :=
  { identity := 3, status := .blocked, priority := 7, deadline := 5 }

def descriptions := [worker.description, controller.description, waiting.description]

theorem configured_fixed_priority :
    Scheduling.FixedPriorityDecision descriptions (.run 2) where
  selected_exists identity selected := by
    cases selected
    exact ⟨controller.description, by simp [descriptions], rfl⟩
  selected_eligible identity selected := by
    cases selected
    exact ⟨controller.description, by simp [descriptions], rfl, rfl⟩
  idle_only_when_none idle := by cases idle
  selected_maximal identity selected := by
    cases selected
    refine ⟨controller.description, by simp [descriptions], rfl, rfl, ?_⟩
    intro task member eligible
    simp [descriptions] at member
    rcases member with rfl | rfl | rfl
    · decide
    · decide
    · cases eligible

theorem only_eligible_task_is_selected :
    ∃ task ∈ descriptions,
      task.identity = 2 ∧ task.eligible = true :=
  Scheduling.selected_task_eligible configured_fixed_priority rfl

theorem configured_policy_is_respected :
    Scheduling.FixedPriorityDecision descriptions (.run 2) :=
  configured_fixed_priority

theorem blocked_task_not_selected : waiting.description.eligible = false := by
  exact blocked_not_eligible waiting rfl

def suspendedTask : Task :=
  { identity := 4, status := .suspended, priority := 7 }

theorem suspended_task_not_selected : suspendedTask.description.eligible = false := by
  exact suspended_not_eligible suspendedTask rfl

def queueBound :
    Contract (Queue Nat)
      (Communication.WithinCapacity initialConfig.queueCapacity) :=
  Communication.fifo_preserves_capacity initialConfig.queueCapacity

theorem queue_length_is_bounded :
    IsInvariant (Queue Nat).system
      (Communication.WithinCapacity initialConfig.queueCapacity) :=
  queueBound.invariant

def blockingQueueBound :
    Contract (BlockingQueue Nat)
      (QueueWithinCapacity initialConfig.queueCapacity) :=
  freeRTOSQueue_preserves_bound initialConfig.queueCapacity

theorem blocking_and_timeout_queue_stays_bounded :
    IsInvariant (BlockingQueue Nat).system
      (QueueWithinCapacity initialConfig.queueCapacity) :=
  blockingQueueBound.invariant

theorem task_isr_authority_is_distinct :
    Allowed .task .queueReceiveBlocking ∧
      ¬ Allowed .interrupt .queueReceiveBlocking := by
  exact ⟨trivial, interrupt_cannot_block_queue⟩

theorem allocator_updates_are_separated
    (state : Memory.AllocatorState Nat Nat) (owner : Nat) :
    Memory.update state 1 (some owner) 2 = state 2 := by
  apply Memory.update_other
  decide

def PriorityBelow (maximum : Nat) (task : Task) : Prop := task.priority < maximum

theorem priority_preserved_by_task_step {maximum : Nat}
    {source target : Task} {input : TaskInput} {output : TaskOutput}
    (bounded : PriorityBelow maximum source)
    (step : TaskStep source input target output) : PriorityBelow maximum target := by
  cases step <;> exact bounded

/-- Automation exposes the initial-bound and preservation obligations. The
caller supplies the profile-specific priority bound interactively. -/
theorem interactive_priority_bound (initial : Task)
    (configuredBound : initial.priority < initialConfig.maxPriorities) :
    IsInvariant (taskProtocol initial).system
      (PriorityBelow initialConfig.maxPriorities) := by
  vkernel_invariant_obligations
  case initial state starts =>
    subst state
    exact configuredBound
  case preserved source label target sourceProperty step =>
    exact priority_preserved_by_task_step sourceProperty step

end VKernel.CaseStudies.FreeRTOS
