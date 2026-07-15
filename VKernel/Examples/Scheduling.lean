import VKernel.Libraries.Scheduling

/-! # Kernel-independent scheduler contracts -/

namespace VKernel.Examples.Scheduling

open VKernel.Libraries.Scheduling

def low : TaskDescription Nat :=
  { identity := 1, eligible := true, priority := 2, deadline := 20 }

def high : TaskDescription Nat :=
  { identity := 2, eligible := true, priority := 10, deadline := 10 }

def blocked : TaskDescription Nat :=
  { identity := 3, eligible := false, priority := 20, deadline := 5 }

def tasks := [low, high, blocked]

def configuration : FixedPriorityConfig :=
  { preemptive := true, timeSlicing := true }

theorem high_is_fixed_priority : FixedPriorityDecision tasks (.run 2) where
  selected_exists identity selected := by
    cases selected
    exact ⟨high, by simp [tasks], rfl⟩
  selected_eligible identity selected := by
    cases selected
    exact ⟨high, by simp [tasks], rfl, rfl⟩
  idle_only_when_none idle := by cases idle
  selected_maximal identity selected := by
    cases selected
    refine ⟨high, by simp [tasks], rfl, rfl, ?_⟩
    intro task member eligible
    simp [tasks] at member
    rcases member with rfl | rfl | rfl
    · decide
    · decide
    · cases eligible

def before : PolicyState := { cursor := 0 }
def after : PolicyState := { cursor := 1 }

theorem scheduler_sound : SchedulerSoundness tasks (.run 2) before after where
  decision_satisfies_policy := high_is_fixed_priority
  policy_state_well_formed := by simp [PolicyState.WellFormed, after, tasks]

def fixedBaseline : SchedulerContract tasks (.run 2) after :=
  scheduler_sound.toBaseline

example : ∃ task ∈ tasks, task.identity = 2 :=
  selected_identity_exists high_is_fixed_priority rfl

example : ∃ task ∈ tasks, task.identity = 2 ∧ task.eligible = true :=
  selected_task_eligible high_is_fixed_priority rfl

example :
    ∃ selected ∈ tasks,
      selected.identity = 2 ∧ selected.eligible = true ∧
      ∀ task ∈ tasks, task.eligible = true → task.priority ≤ selected.priority :=
  fixed_priority_selects_maximal high_is_fixed_priority

example : FixedPriorityDecision tasks (.run 2) :=
  decision_satisfies_relation scheduler_sound

example : after.WellFormed tasks.length :=
  policy_state_remains_well_formed scheduler_sound

example : (updatePolicyOnly tasks (.run 2) after).1 = tasks :=
  scheduler_touches_only_policy_state tasks (.run 2) after

def noEligible : List (TaskDescription Nat) :=
  [{ identity := 4, eligible := false, priority := 1, deadline := 30 }]

theorem idle_sound : FixedPriorityDecision noEligible (.idle) where
  selected_exists identity selected := by cases selected
  selected_eligible identity selected := by cases selected
  idle_only_when_none _ task member := by
    simp [noEligible] at member
    subst task
    rfl
  selected_maximal identity selected := by cases selected

example : ∀ task ∈ noEligible, task.eligible = false :=
  idle_satisfies_policy idle_sound

theorem round_robin_alternative :
    RoundRobinDecision tasks before after (.run 1) where
  selected_eligible identity selected := by
    cases selected
    exact ⟨low, by simp [tasks], rfl, rfl⟩
  idle_only_when_none idle := by cases idle
  cursor_well_formed := by simp [PolicyState.WellFormed, after, tasks]

def roundRobinBaseline : SchedulerContract tasks (.run 1) after :=
  round_robin_alternative.toBaseline

end VKernel.Examples.Scheduling
