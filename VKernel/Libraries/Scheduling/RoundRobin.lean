import VKernel.Libraries.Scheduling.Basic

/-! # Round-robin policy relation -/

namespace VKernel.Libraries.Scheduling

universe u
variable {Id : Type u}

/-- The policy relation exposes the fairness-relevant cursor rather than
embedding a kernel ready queue. -/
structure RoundRobinDecision (tasks : List (TaskDescription Id))
    (before after : PolicyState) (decision : Decision Id) : Prop where
  selected_eligible : ∀ identity, decision = .run identity →
    ∃ task ∈ tasks, task.identity = identity ∧ task.eligible = true
  idle_only_when_none : decision = .idle →
    ∀ task ∈ tasks, task.eligible = false
  cursor_well_formed : after.WellFormed tasks.length

theorem roundRobin_selected_eligible {tasks : List (TaskDescription Id)}
    {before after : PolicyState} {identity : Id}
    (sound : RoundRobinDecision tasks before after (.run identity)) :
    ∃ task ∈ tasks, task.identity = identity ∧ task.eligible = true :=
  sound.selected_eligible identity rfl

def RoundRobinDecision.toBaseline {tasks : List (TaskDescription Id)}
    {before after : PolicyState} {decision : Decision Id}
    (sound : RoundRobinDecision tasks before after decision) :
    SchedulerContract tasks decision after where
  selected_exists identity selected := by
    obtain ⟨task, member, same, eligible⟩ := sound.selected_eligible identity selected
    exact ⟨task, member, same⟩
  selected_eligible := sound.selected_eligible
  idle_only_when_none := sound.idle_only_when_none
  policy_state_well_formed := sound.cursor_well_formed

end VKernel.Libraries.Scheduling
