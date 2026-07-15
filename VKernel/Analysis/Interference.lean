/-! # Interference-channel inventories and evidence reports -/

namespace VKernel.Analysis

universe u v w

inductive Disposition where
  | permitted | excluded | controlled
  deriving Repr, DecidableEq

structure ChannelEvidence (Channel : Type u) (Assumption : Type v) where
  channel : Channel
  disposition : Disposition
  assumptions : List Assumption
  rationale : String

structure InterferenceReport (Claim Channel : Type u) (Assumption : Type v)
    (Evidence : Type w) where
  claim : Claim
  scope : String
  assumptions : List Assumption
  channels : List (ChannelEvidence Channel Assumption)
  evidence : List Evidence
  unresolved : List String := []

end VKernel.Analysis
