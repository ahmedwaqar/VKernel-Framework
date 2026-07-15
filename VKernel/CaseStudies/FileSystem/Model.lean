import VKernel.CaseStudies.FileSystem.Storage

/-! # Standalone filesystem metadata and commands -/

namespace VKernel.CaseStudies.FileSystem

open VKernel.Module

universe u
variable {Data : Type u}

abbrev FileId := Nat

structure Entry where
  file : FileId
  block : BlockId
  deriving Repr, DecidableEq

structure FileSystemState where
  entries : List Entry
  deriving Repr, DecidableEq

def emptyFileSystem : FileSystemState := ⟨[]⟩

inductive FileSystemInput (Data : Type u) where
  | create (file : FileId) (block : BlockId) (initialData : Data)
  | read (file : FileId)
  | write (file : FileId) (data : Data)

inductive FileSystemOutput (Data : Type u) where
  | storage (request : StorageInput Data)
  | created
  | missing

inductive FileSystemStep : FileSystemState → FileSystemInput Data →
    FileSystemState → FileSystemOutput Data → Prop where
  | create (state) (file) (block) (data)
      (freshFile : file ∉ state.entries.map Entry.file)
      (freshBlock : block ∉ state.entries.map Entry.block) :
      FileSystemStep state (.create file block data)
        ⟨{ file := file, block := block } :: state.entries⟩ .created
  | read (state) (file) (entry) (present : entry ∈ state.entries)
      (sameFile : entry.file = file) :
      FileSystemStep state (.read file) state (.storage (.read entry.block))
  | write (state) (file) (data) (entry) (present : entry ∈ state.entries)
      (sameFile : entry.file = file) :
      FileSystemStep state (.write file data) state
        (.storage (.write entry.block data))
  | readMissing (state) (file) (missing : file ∉ state.entries.map Entry.file) :
      FileSystemStep state (.read file) state .missing
  | writeMissing (state) (file) (data)
      (missing : file ∉ state.entries.map Entry.file) :
      FileSystemStep state (.write file data) state .missing

def fileSystem : Component FileSystemState (FileSystemInput Data)
    (FileSystemOutput Data) where
  Initial state := state = emptyFileSystem
  Step := FileSystemStep

def Consistent (state : FileSystemState) : Prop :=
  (state.entries.map Entry.file).Nodup ∧
  (state.entries.map Entry.block).Nodup

theorem fileSystem_consistent :
    Contract (fileSystem (Data := Data)) Consistent where
  initial state initial := by
    subst state
    simp [Consistent, emptyFileSystem]
  preserved source input target output consistent step := by
    cases step with
    | create file block data freshFile freshBlock =>
        exact ⟨List.nodup_cons.mpr ⟨freshFile, consistent.1⟩,
          List.nodup_cons.mpr ⟨freshBlock, consistent.2⟩⟩
    | read => exact consistent
    | write => exact consistent
    | readMissing => exact consistent
    | writeMissing => exact consistent

end VKernel.CaseStudies.FileSystem
