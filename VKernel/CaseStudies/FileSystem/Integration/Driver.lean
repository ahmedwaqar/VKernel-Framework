import VKernel.Module
import VKernel.CaseStudies.FileSystem.Storage

/-! # Queued block-driver abstraction -/

namespace VKernel.CaseStudies.FileSystem.Integration

open VKernel.Module

universe u
variable {Data : Type u}

structure Request (Data : Type u) where
  identity : Nat
  task : Nat
  operation : VKernel.CaseStudies.FileSystem.StorageInput Data

structure DriverState (Data : Type u) where
  queued : List (Request Data)
  completed : List Nat

inductive DriverInput (Data : Type u) where
  | submit (request : Request Data)
  | completeNext

inductive DriverOutput (Data : Type u) where
  | queued (identity : Nat)
  | completion (request : Request Data)
  | idle

inductive DriverStep : DriverState Data → DriverInput Data →
    DriverState Data → DriverOutput Data → Prop where
  | submit (state) (request) :
      DriverStep state (.submit request)
        { state with queued := state.queued ++ [request] } (.queued request.identity)
  | complete (state) (request) (rest) (head : state.queued = request :: rest) :
      DriverStep state .completeNext
        { queued := rest, completed := state.completed ++ [request.identity] }
        (.completion request)
  | idle (state) (empty : state.queued = []) :
      DriverStep state .completeNext state .idle

def queuedDriver : Component (DriverState Data) (DriverInput Data) (DriverOutput Data) where
  Initial state := state = ⟨[], []⟩
  Step := DriverStep

end VKernel.CaseStudies.FileSystem.Integration
