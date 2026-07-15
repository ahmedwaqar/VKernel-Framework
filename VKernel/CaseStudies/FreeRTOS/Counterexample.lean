import VKernel.CaseStudies.FreeRTOS.Task
import VKernel.Analysis

/-! # Readable counterexample for an invalid scheduler model -/

namespace VKernel.CaseStudies.FreeRTOS

open VKernel.Core VKernel.Analysis

structure AuditState where
  scheduledBlocked : Bool
  deriving Repr, DecidableEq

def safeAudit : AuditState := ⟨false⟩
def violatedAudit : AuditState := ⟨true⟩

inductive InvalidStep : AuditState → Unit → AuditState → Prop where
  | selectBlocked : InvalidStep safeAudit () violatedAudit

def invalidScheduler : System AuditState Unit where
  Initial state := state = safeAudit
  Step := InvalidStep

def invalidSuccessors : AuditState → List (Unit × AuditState)
  | ⟨false⟩ => [((), violatedAudit)]
  | ⟨true⟩ => []

def invalidGenerator : ExhaustiveGenerator invalidScheduler where
  initialStates := [safeAudit]
  successors := invalidSuccessors
  initial_sound state member := by simpa [invalidScheduler] using member
  successors_sound source label target member := by
    cases source with
    | mk flag =>
        cases flag <;> simp [invalidSuccessors] at member
        · obtain ⟨rfl, rfl⟩ := member
          exact .selectBlocked
  initial_complete state initial := by simpa [invalidScheduler] using initial
  successors_complete source label target step := by
    cases step
    simp [invalidSuccessors, safeAudit]

def schedulerSafe (state : AuditState) : Bool := !state.scheduledBlocked

def invalidTrace : ExplorationResult AuditState Unit :=
  boundedExplore invalidGenerator schedulerSafe 1

theorem invalid_scheduler_has_readable_counterexample :
    match invalidTrace with
    | .counterexample trace => trace.steps ≠ []
    | _ => False := by
  change [((), violatedAudit)] ≠ []
  decide

end VKernel.CaseStudies.FreeRTOS
