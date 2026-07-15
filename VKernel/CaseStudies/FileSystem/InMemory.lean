import VKernel.CaseStudies.FileSystem.Storage

/-! # Executable in-memory storage provider -/

namespace VKernel.CaseStudies.FileSystem

open VKernel.Core VKernel.Module

universe u
variable {Data : Type u}

def inMemory : Implementation (storageProtocol (Data := Data)) where
  initialStates := [emptyStorage]
  execute state input := [storageTransition state input]
  initial_sound state member := by simpa [storageProtocol] using member
  execute_sound source input target output member := by
    have equality : (target, output) = storageTransition source input := by
      simpa using member
    exact equality.symm

theorem inMemory_complete : (inMemory (Data := Data)).Complete := by
  constructor
  · intro state initial
    simpa [inMemory, storageProtocol] using initial
  · intro source input target output step
    have equality : (target, output) = storageTransition source input := step.symm
    simpa [inMemory] using equality

/-- Identity simulation is the substitutability boundary: any provider whose
steps are sound for this protocol can replace another without changing client
proofs over the protocol. -/
def storageRefinement :
    Refines (storageProtocol (Data := Data)) (storageProtocol (Data := Data)) where
  relation abstract concrete := abstract = concrete
  initial concrete initial := ⟨concrete, initial, rfl⟩
  step abstract concreteSource concreteLabel concreteTarget related step := by
    subst abstract
    exact ⟨[(concreteLabel, concreteTarget)], concreteTarget,
      Execution.single step, rfl⟩

theorem provider_step_substitutable
    (provider : Implementation (storageProtocol (Data := Data)))
    {source : StorageState Data} {input : StorageInput Data}
    {target : StorageState Data} {output : StorageOutput Data}
    (generated : (target, output) ∈ provider.execute source input) :
    (storageProtocol (Data := Data)).Step source input target output :=
  provider.step_is_allowed generated

end VKernel.CaseStudies.FileSystem
