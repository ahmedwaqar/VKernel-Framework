import VKernel.Libraries.Scheduling.Basic

/-! # Fixed-priority policy and soundness contract -/

namespace VKernel.Libraries.Scheduling

universe u
variable {Id : Type u}

structure FixedPriorityDecision (tasks : List (TaskDescription Id))
    (decision : Decision Id) : Prop where
  selected_exists : ∀ identity, decision = .run identity →
    ∃ task ∈ tasks, task.identity = identity
  selected_eligible : ∀ identity, decision = .run identity →
    ∃ task ∈ tasks, task.identity = identity ∧ task.eligible = true
  idle_only_when_none : decision = .idle →
    ∀ task ∈ tasks, task.eligible = false
  selected_maximal : ∀ identity, decision = .run identity →
    ∃ selected ∈ tasks,
      selected.identity = identity ∧ selected.eligible = true ∧
      ∀ task ∈ tasks, task.eligible = true → task.priority ≤ selected.priority

theorem selected_identity_exists {tasks : List (TaskDescription Id)}
    {decision : Decision Id} (sound : FixedPriorityDecision tasks decision)
    {identity : Id} (selected : decision = .run identity) :
    ∃ task ∈ tasks, task.identity = identity :=
  sound.selected_exists identity selected

theorem selected_task_eligible {tasks : List (TaskDescription Id)}
    {decision : Decision Id} (sound : FixedPriorityDecision tasks decision)
    {identity : Id} (selected : decision = .run identity) :
    ∃ task ∈ tasks, task.identity = identity ∧ task.eligible = true :=
  sound.selected_eligible identity selected

theorem idle_satisfies_policy {tasks : List (TaskDescription Id)}
    (sound : FixedPriorityDecision tasks (.idle)) :
    ∀ task ∈ tasks, task.eligible = false :=
  sound.idle_only_when_none rfl

theorem fixed_priority_selects_maximal {tasks : List (TaskDescription Id)}
    {identity : Id} (sound : FixedPriorityDecision tasks (.run identity)) :
    ∃ selected ∈ tasks,
      selected.identity = identity ∧ selected.eligible = true ∧
      ∀ task ∈ tasks, task.eligible = true → task.priority ≤ selected.priority :=
  sound.selected_maximal identity rfl

/-- A scheduler contract is independent of a kernel: it consumes task
descriptions and returns a policy decision and policy-local state. -/
structure SchedulerSoundness (tasks : List (TaskDescription Id))
    (decision : Decision Id) (before after : PolicyState) : Prop where
  decision_satisfies_policy : FixedPriorityDecision tasks decision
  policy_state_well_formed : after.WellFormed tasks.length

def SchedulerSoundness.toBaseline {tasks : List (TaskDescription Id)}
    {decision : Decision Id} {before after : PolicyState}
    (sound : SchedulerSoundness tasks decision before after) :
    SchedulerContract tasks decision after where
  selected_exists := sound.decision_satisfies_policy.selected_exists
  selected_eligible := sound.decision_satisfies_policy.selected_eligible
  idle_only_when_none := sound.decision_satisfies_policy.idle_only_when_none
  policy_state_well_formed := sound.policy_state_well_formed

theorem decision_satisfies_relation {tasks : List (TaskDescription Id)}
    {decision : Decision Id} {before after : PolicyState}
    (sound : SchedulerSoundness tasks decision before after) :
    FixedPriorityDecision tasks decision := sound.decision_satisfies_policy

theorem policy_state_remains_well_formed {tasks : List (TaskDescription Id)}
    {decision : Decision Id} {before after : PolicyState}
    (sound : SchedulerSoundness tasks decision before after) :
    after.WellFormed tasks.length := sound.policy_state_well_formed

def updatePolicyOnly (tasks : List (TaskDescription Id))
    (_decision : Decision Id) (next : PolicyState) :
    List (TaskDescription Id) × PolicyState := (tasks, next)

theorem scheduler_touches_only_policy_state
    (tasks : List (TaskDescription Id)) (decision : Decision Id)
    (next : PolicyState) : (updatePolicyOnly tasks decision next).1 = tasks := rfl

end VKernel.Libraries.Scheduling
