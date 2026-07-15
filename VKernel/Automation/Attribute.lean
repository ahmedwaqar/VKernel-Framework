import Batteries.Lean.TagAttribute

/-! # Declaration attributes used to reconstruct proof context indexes -/

namespace VKernel.Automation

open Lean

initialize contractAttribute : TagAttribute ←
  registerTagAttribute `vkernel_contract "VKernel component contract"

initialize invariantAttribute : TagAttribute ←
  registerTagAttribute `vkernel_invariant "VKernel invariant theorem"

initialize frameAttribute : TagAttribute ←
  registerTagAttribute `vkernel_frame "VKernel frame theorem"

initialize refinementAttribute : TagAttribute ←
  registerTagAttribute `vkernel_refinement "VKernel refinement theorem"

initialize assumptionAttribute : TagAttribute ←
  registerTagAttribute `vkernel_assumption "Explicit VKernel model assumption"

def registeredContracts (environment : Environment) : Array Name :=
  contractAttribute.getDecls environment

def registeredInvariants (environment : Environment) : Array Name :=
  invariantAttribute.getDecls environment

def registeredFrames (environment : Environment) : Array Name :=
  frameAttribute.getDecls environment

def registeredRefinements (environment : Environment) : Array Name :=
  refinementAttribute.getDecls environment

def registeredAssumptions (environment : Environment) : Array Name :=
  assumptionAttribute.getDecls environment

end VKernel.Automation
