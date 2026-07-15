import VKernel.Analysis

/-! # Scoped filesystem integration interference report -/

namespace VKernel.CaseStudies.FileSystem.Integration

open VKernel.Analysis

inductive Claim where | metadataSchedulerSeparation
  deriving Repr, DecidableEq

inductive Channel where
  | requestQueue | completion | interrupt | dma | cache | weakMemory | crash
  deriving Repr, DecidableEq

inductive Assumption where | singleCore | sequentialConsistency | noDMA | noCrash
  deriving Repr, DecidableEq

inductive Evidence where | frameTheorems | jointInvariant | scopedNoninterference
  deriving Repr, DecidableEq

def channel (name : Channel) (disposition : Disposition) (reason : String) :
    ChannelEvidence Channel Assumption where
  channel := name
  disposition := disposition
  assumptions := [.singleCore, .sequentialConsistency]
  rationale := reason

def interferenceReport : InterferenceReport Claim Channel Assumption Evidence where
  claim := .metadataSchedulerSeparation
  scope := "filesystem metadata, scheduler policy state, queued request/completion adapter"
  assumptions := [.singleCore, .sequentialConsistency, .noDMA, .noCrash]
  channels :=
    [channel .requestQueue .controlled "joint phase invariant",
     channel .completion .controlled "matching completion protocol",
     channel .interrupt .controlled "explicit interrupt completion transition",
     channel .dma .excluded "DMA is outside the model",
     channel .cache .excluded "cache effects are outside the model",
     channel .weakMemory .excluded "sequential consistency is assumed",
     channel .crash .excluded "crash recovery is outside the model"]
  evidence := [.frameTheorems, .jointInvariant, .scopedNoninterference]
  unresolved := []

end VKernel.CaseStudies.FileSystem.Integration
