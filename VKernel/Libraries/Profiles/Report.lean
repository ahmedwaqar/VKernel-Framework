import VKernel.Analysis
import VKernel.Libraries.Profiles.Partitioned

/-! # Partition freedom-from-interference evidence report -/

namespace VKernel.Libraries.Profiles.Partitioned

open VKernel.Analysis

inductive IsolationClaim where | scopedPartitionSeparation
  deriving Repr, DecidableEq

inductive InterferenceChannel where
  | memoryA | memoryB | ipc | scheduler | injectedFault
  | dma | cache | weakMemory | sharedDevice | crash
  deriving Repr, DecidableEq

inductive ProfileAssumption where
  | domainEnforcement | budgetEnforcement | boundedFaults | sequentialConsistency
  deriving Repr, DecidableEq

inductive ProfileEvidence where
  | spatialFrames | temporalContract | ipcDirection
  | authorityPreservation | faultContainment | observationalTheorem
  deriving Repr, DecidableEq

def evidenceChannel (name : InterferenceChannel) (disposition : Disposition)
    (reason : String) : ChannelEvidence InterferenceChannel ProfileAssumption where
  channel := name
  disposition := disposition
  assumptions := [.domainEnforcement, .budgetEnforcement, .boundedFaults,
    .sequentialConsistency]
  rationale := reason

def freedomFromInterferenceReport :
    InterferenceReport IsolationClaim InterferenceChannel ProfileAssumption ProfileEvidence where
  claim := .scopedPartitionSeparation
  scope := "two software partitions, permitted A-to-B IPC, fixed logical budgets, bounded A faults"
  assumptions := [.domainEnforcement, .budgetEnforcement, .boundedFaults,
    .sequentialConsistency]
  channels :=
    [evidenceChannel .memoryA .controlled "left spatial frame",
     evidenceChannel .memoryB .controlled "right spatial frame",
     evidenceChannel .ipc .permitted "declared A-to-B mailbox protocol",
     evidenceChannel .scheduler .controlled "temporal allocation contract",
     evidenceChannel .injectedFault .controlled "bounded fault transition and right view frame",
     evidenceChannel .dma .excluded "not modeled",
     evidenceChannel .cache .excluded "not modeled",
     evidenceChannel .weakMemory .excluded "sequential consistency assumed",
     evidenceChannel .sharedDevice .excluded "no shared device in this profile",
     evidenceChannel .crash .excluded "crash recovery not modeled"]
  evidence := [.spatialFrames, .temporalContract, .ipcDirection,
    .authorityPreservation, .faultContainment, .observationalTheorem]
  unresolved := []

end VKernel.Libraries.Profiles.Partitioned
