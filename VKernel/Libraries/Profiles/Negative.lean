import VKernel.Architecture
import VKernel.Module
import VKernel.Libraries.Profiles.Common

/-! # Architecture declarations alone do not prove isolation -/

namespace VKernel.Libraries.Profiles.Negative

open VKernel.Libraries.Profiles VKernel.Module

structure State where
  publicValue : Bool
  secretValue : Bool
  deriving Repr, DecidableEq

def leaking : Component State Unit Unit where
  Initial _ := True
  Step source _ target _ := target = ⟨source.secretValue, source.secretValue⟩

def publicView : VKernel.Core.Observation State Bool := ⟨State.publicValue⟩

theorem declared_partitions_do_not_imply_noninterference :
    ¬ ObservationalNoninterference leaking publicView := by
  intro claimed
  have contradiction := claimed
    (leftSource := ⟨false, false⟩) (rightSource := ⟨false, true⟩)
    (input := ()) (leftTarget := ⟨false, false⟩)
    (rightTarget := ⟨true, true⟩) (output := ()) rfl rfl rfl
  cases contradiction

end VKernel.Libraries.Profiles.Negative
