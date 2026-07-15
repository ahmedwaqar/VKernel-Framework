import VKernel.CaseStudies.FileSystem.Integration.Model
import VKernel.Module.RelyGuarantee

/-! # Filesystem integration and interference proofs -/

namespace VKernel.CaseStudies.FileSystem.Integration

open VKernel.Core VKernel.Module
open VKernel.CaseStudies.FileSystem

universe u
variable {Data : Type u}

theorem filesystem_step_frames_scheduler
    {source target : State Data} {command : FileSystemInput Data}
    {output : Output Data}
    (step : Step source (.filesystem command) target output) :
    schedulerView.observe target = schedulerView.observe source := by
  cases step
  rfl

theorem scheduling_step_frames_filesystem
    {source target : State Data}
    {next : VKernel.Libraries.Scheduling.PolicyState} {output : Output Data}
    (step : Step source (.schedule next) target output) :
    filesystemView.observe target = filesystemView.observe source := by
  cases step
  rfl

def updateFilesystem (state : State Data) (filesystem : FileSystemState) : State Data :=
  { state with filesystem := filesystem }

def updateScheduler (state : State Data)
    (scheduler : VKernel.Libraries.Scheduling.PolicyState) : State Data :=
  { state with scheduler := scheduler }

theorem disjoint_filesystem_scheduler_updates_commute
    (state : State Data) (filesystem : FileSystemState)
    (scheduler : VKernel.Libraries.Scheduling.PolicyState) :
    updateScheduler (updateFilesystem state filesystem) scheduler =
      updateFilesystem (updateScheduler state scheduler) filesystem := rfl

theorem completion_wakes_only_matching_waiter
    {source target : State Data} {request : WaitRequest} {task : Nat}
    (step : Step source (.wake request) target (.woken task)) :
    task = request.task ∧ source.waiter = some request := by
  cases step
  exact ⟨rfl, ‹source.waiter = some request›⟩

theorem joint_invariant_contract :
    Contract (system (Data := Data)) JointInvariant where
  initial state initial := by
    subst state
    rfl
  preserved source input target output invariant step := by
    cases step with
    | filesystem => exact invariant
    | schedule => exact invariant
    | submit request idle noWaiter => rfl
    | driverComplete request pending matching => exact matching
    | interruptComplete request pending matching => exact matching
    | wake request completed matching => rfl
    | ignoredCompletion => exact invariant

theorem joint_request_completion_invariant :
    IsInvariant (system (Data := Data)).system JointInvariant :=
  joint_invariant_contract.invariant

/-- Noninterference scoped specifically to scheduling transitions and the
filesystem metadata observation. -/
theorem scheduling_observational_noninterference
    {leftSource rightSource leftTarget rightTarget : State Data}
    {next : VKernel.Libraries.Scheduling.PolicyState}
    {leftOutput rightOutput : Output Data}
    (sameView : filesystemView.observe leftSource = filesystemView.observe rightSource)
    (leftStep : Step leftSource (.schedule next) leftTarget leftOutput)
    (rightStep : Step rightSource (.schedule next) rightTarget rightOutput) :
    filesystemView.observe leftTarget = filesystemView.observe rightTarget := by
  rw [scheduling_step_frames_filesystem leftStep,
    scheduling_step_frames_filesystem rightStep]
  exact sameView

def driverRG : RelyGuarantee (State Data) where
  Rely _ _ := True
  Guarantee source target :=
    ∃ request, source.phase = .pending request ∧ target.phase = .completed request

def waiterRG : RelyGuarantee (State Data) where
  Rely _ _ := True
  Guarantee source target :=
    ∃ request, source.phase = .completed request ∧ target.phase = .idle

theorem shared_interaction_compatible :
    RelyGuarantee.Compatible (driverRG (Data := Data)) (waiterRG (Data := Data)) := by
  constructor <;> intros <;> trivial

end VKernel.CaseStudies.FileSystem.Integration
