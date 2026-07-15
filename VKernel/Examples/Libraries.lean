import VKernel.Libraries

/-! # Foundational library smoke examples -/

namespace VKernel.Examples.Libraries

open VKernel.Libraries
open VKernel.Module

inductive QueueKind
inductive SemaphoreKind
inductive MutexKind
inductive AllocatorKind

def queueInstance : ProtocolInstance QueueKind (List Nat)
    (Communication.FIFOInput Nat) (Communication.FIFOOutput Nat) :=
  ⟨⟨1⟩, (Communication.boundedFIFO 4).toProtocol⟩

def semaphoreInstance : ProtocolInstance SemaphoreKind Nat
    Synchronization.SemaphoreInput Synchronization.SemaphoreOutput :=
  ⟨⟨2⟩, (Synchronization.countingSemaphore 3 1).toProtocol⟩

def mutexInstance : ProtocolInstance MutexKind (Option Nat)
    (Synchronization.MutexInput Nat) Synchronization.MutexOutput :=
  ⟨⟨3⟩, (Synchronization.mutex (Owner := Nat)).toProtocol⟩

def allocatorInstance : ProtocolInstance AllocatorKind
    (Memory.AllocatorState Nat Nat) (Memory.AllocatorInput Nat Nat)
    Memory.AllocatorOutput :=
  ⟨⟨4⟩, (Memory.allocator (RegionId := Nat) (Owner := Nat)).toProtocol⟩

def queueContract :=
  Communication.fifo_preserves_capacity (Message := Nat) 4

def semaphoreContract :=
  Synchronization.counting_preserves_bound 3 1

example : Synchronization.owner_unique
    (state := some (7 : Nat)) (left := 7) (right := 7) rfl rfl = rfl := rfl

example :
    Memory.update (RegionId := Nat) (Owner := Nat) Memory.empty 1 (some 9) 2 = none := by
  apply Memory.update_other
  decide

example :
    Time.logicalClock.Step 5 (.advance 3) 8 .advanced := rfl

example : Time.TimedOut 5 3 8 := by
  change 8 ≤ 8
  exact Nat.le_refl 8

end VKernel.Examples.Libraries
