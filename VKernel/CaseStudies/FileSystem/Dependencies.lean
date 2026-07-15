/-! # Explicit protocol-only dependency declaration -/

namespace VKernel.CaseStudies.FileSystem

structure DependencyReport where
  requiredProtocols : List String
  optionalProtocols : List String
  implementationModules : List String
  deriving Repr, DecidableEq

def dependencies : DependencyReport where
  requiredProtocols := ["BlockStorage"]
  optionalProtocols := ["Allocation", "Synchronization"]
  implementationModules := []

theorem no_implementation_dependency : dependencies.implementationModules = [] := rfl

end VKernel.CaseStudies.FileSystem
