import VKernel.Core.Identity
import VKernel.Module.Protocol

/-! # Typed protocol-instance references -/

namespace VKernel.Module

universe u v w x

/-- A typed reference paired with the protocol implemented by that instance. -/
structure ProtocolInstance (Kind : Type u) (State : Type v)
    (Input : Type w) (Output : Type x) where
  reference : Core.Ref Kind
  protocol : Protocol State Input Output

/-- Laws required of a store of independently addressed local states. The
representation is deliberately abstract: maps, arrays, and functional stores
can all implement this interface. -/
structure InstanceStore (Kind : Type u) (Local : Type v) (Store : Type w) where
  read : Store → Core.Ref Kind → Option Local
  write : Store → Core.Ref Kind → Local → Store
  read_written : ∀ store reference value,
    read (write store reference value) reference = some value
  read_other : ∀ store changed untouched value,
    changed ≠ untouched →
    read (write store changed value) untouched = read store untouched

namespace InstanceStore

variable {Kind : Type u} {Local : Type v} {Store : Type w}

theorem identity_preserved (instances : InstanceStore Kind Local Store)
    (store : Store) (reference : Core.Ref Kind) (value : Local) :
    instances.read (instances.write store reference value) reference = some value :=
  instances.read_written store reference value

theorem local_state_separated (instances : InstanceStore Kind Local Store)
    (store : Store) (changed untouched : Core.Ref Kind) (value : Local)
    (different : changed ≠ untouched) :
    instances.read (instances.write store changed value) untouched =
      instances.read store untouched :=
  instances.read_other store changed untouched value different

end InstanceStore
end VKernel.Module
