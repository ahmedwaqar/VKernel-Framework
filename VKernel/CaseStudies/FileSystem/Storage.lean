import VKernel.Module

/-! # Abstract block-storage protocol -/

namespace VKernel.CaseStudies.FileSystem

open VKernel.Module

universe u
variable {Data : Type u}

abbrev BlockId := Nat

abbrev StorageState (Data : Type u) := BlockId → Option Data

inductive StorageInput (Data : Type u) where
  | read (block : BlockId)
  | write (block : BlockId) (data : Data)

inductive StorageOutput (Data : Type u) where
  | data (block : BlockId) (value : Option Data)
  | written (block : BlockId)

def emptyStorage : StorageState Data := fun _ => none

def writeBlock (state : StorageState Data) (block : BlockId) (data : Data) :
    StorageState Data :=
  fun current => if current = block then some data else state current

def storageTransition : StorageState Data → StorageInput Data →
    StorageState Data × StorageOutput Data
  | state, .read block => (state, .data block (state block))
  | state, .write block data => (writeBlock state block data, .written block)

def storageProtocol : Component (StorageState Data) (StorageInput Data)
    (StorageOutput Data) where
  Initial state := state = emptyStorage
  Step source input target output := storageTransition source input = (target, output)

theorem write_same (state : StorageState Data) (block : BlockId) (data : Data) :
    writeBlock state block data block = some data := by simp [writeBlock]

theorem write_other (state : StorageState Data) (changed untouched : BlockId)
    (data : Data) (different : untouched ≠ changed) :
    writeBlock state changed data untouched = state untouched := by
  simp [writeBlock, different]

end VKernel.CaseStudies.FileSystem
