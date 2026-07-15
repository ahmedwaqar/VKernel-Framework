import VKernel.Libraries.Profiles.Common
import VKernel.Libraries.Communication

/-! # Monolithic architecture profile -/

namespace VKernel.Libraries.Profiles.Monolithic

open VKernel.Libraries.Profiles

def application := agent 1 [.application]
def kernel := agent 2 [.kernel]
def service := agent 3 [.server]

def domain : VKernel.Architecture.Domain AgentKind Role DomainId where
  identifier := .monolith
  members := [application, kernel, service]

def profile : VKernel.Architecture.Profile AgentKind Role DomainId Channel where
  domains := [domain]
  flows := [⟨.monolith, .monolith, .directCall⟩]

/-- Architecture-neutral FIFO reasoning is reused without alteration. -/
def fifoContractReused :=
  VKernel.Libraries.Communication.fifo_preserves_capacity (Message := Nat) 8

end VKernel.Libraries.Profiles.Monolithic
