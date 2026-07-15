import VKernel.CaseStudies.FileSystem

/-! # Standalone filesystem over the in-memory storage provider -/

namespace VKernel.Examples.FileSystem

open VKernel.CaseStudies.FileSystem

def firstEntry : Entry := { file := 1, block := 7 }
def afterCreate : FileSystemState := ⟨[firstEntry]⟩

example : FileSystemStep (Data := Nat) emptyFileSystem (.create 1 7 42)
    afterCreate .created := by
  apply FileSystemStep.create <;> simp [emptyFileSystem]

example : Consistent afterCreate := by
  simp [Consistent, afterCreate, firstEntry]

def stored : StorageState Nat := writeBlock emptyStorage 7 42

example : (storageProtocol (Data := Nat)).Step emptyStorage (.write 7 42)
    stored (.written 7) := rfl

example : (stored 7) = some 42 := write_same emptyStorage 7 42

example :
    (stored, StorageOutput.written 7) ∈
      (inMemory (Data := Nat)).execute emptyStorage (.write 7 42) := by
  simp [inMemory, storageTransition, stored]

example : (inMemory (Data := Nat)).Complete := inMemory_complete

example : dependencies.requiredProtocols = ["BlockStorage"] := rfl
example : dependencies.implementationModules = [] := no_implementation_dependency

end VKernel.Examples.FileSystem
