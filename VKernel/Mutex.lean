import VKernel.Legacy.Module
import VKernel.Basic

/-!
# Mutex service

This module illustrates an executable service with a local safety contract. It
does not modify kernel state and can be composed with other services by
`Service.product`.
-/

namespace VKernel.Mutex
open VKernel

abbrev MutexId := Nat

/-- The environment exposes only identities allowed to interact with services. -/
structure Env where
  tasks : List TaskId
  deriving Repr, DecidableEq

structure Slot where
  owner : Option TaskId := none
  waiters : List TaskId := []
  deriving Repr, DecidableEq

abbrev State := MutexId → Slot

inductive Command where
  | acquire (task : TaskId) (mutex : MutexId)
  | release (task : TaskId) (mutex : MutexId)
  deriving Repr, DecidableEq

inductive Event where
  | acquired (task : TaskId) (mutex : MutexId)
  | queued (task : TaskId) (mutex : MutexId)
  | released (task : TaskId) (mutex : MutexId)
  | transferred (previous next : TaskId) (mutex : MutexId)
  | denied (task : TaskId) (mutex : MutexId)
  deriving Repr, DecidableEq

def empty : State := fun _ => {}

def update (state : State) (id : MutexId) (slot : Slot) : State :=
  fun current => if current = id then slot else state current

def handle (env : Env) (command : Command) (state : State) : State × List Event :=
  match command with
  | .acquire task mutex =>
      if task ∉ env.tasks then (state, [.denied task mutex])
      else
        let slot := state mutex
        match slot.owner with
        | none =>
            (update state mutex { slot with owner := some task }, [.acquired task mutex])
        | some owner =>
            if owner = task ∨ task ∈ slot.waiters then (state, [.denied task mutex])
            else
              (update state mutex { slot with waiters := slot.waiters ++ [task] },
                [.queued task mutex])
  | .release task mutex =>
      let slot := state mutex
      if slot.owner ≠ some task then (state, [.denied task mutex])
      else
        match slot.waiters with
        | [] =>
            (update state mutex { slot with owner := none }, [.released task mutex])
        | next :: rest =>
            (update state mutex { owner := some next, waiters := rest },
              [.transferred task next mutex])

def service : Service Env Command Event State where
  initial := empty
  handle := handle

/-- Every owner and waiter is an identity authorized by the environment. -/
def ParticipantsKnown (env : Env) (state : State) : Prop :=
  ∀ mutex,
    (∀ owner, (state mutex).owner = some owner → owner ∈ env.tasks) ∧
    ∀ waiter ∈ (state mutex).waiters, waiter ∈ env.tasks

theorem empty_participantsKnown (env : Env) : ParticipantsKnown env empty := by
  intro mutex
  simp [empty]

private theorem update_other (state : State) (id other : MutexId) (slot : Slot)
    (h : other ≠ id) : update state id slot other = state other := by
  simp [update, h]

private theorem update_same (state : State) (id : MutexId) (slot : Slot) :
    update state id slot id = slot := by simp [update]

theorem handle_participantsKnown (env : Env) (command : Command) (state : State)
    (safe : ParticipantsKnown env state) :
    ParticipantsKnown env (handle env command state).1 := by
  intro queried
  cases command with
  | acquire task mutex =>
      simp only [handle]
      split
      · exact safe queried
      · rename_i known
        have taskKnown : task ∈ env.tasks := by simpa using known
        split
        · rename_i free
          by_cases same : queried = mutex
          · subst queried
            constructor
            · intro current h
              simp [update] at h
              simpa [h] using taskKnown
            · intro waiter h
              apply (safe mutex).2 waiter
              simpa [update] using h
          · simpa [update_other state mutex queried _ same] using safe queried
        · rename_i owner occupied
          split
          · exact safe queried
          · rename_i fresh
            by_cases same : queried = mutex
            · subst queried
              constructor
              · intro current h
                apply (safe mutex).1 current
                simpa [update] using h
              · intro waiter h
                have member : waiter ∈ (state mutex).waiters ++ [task] := by
                  simpa [update] using h
                rw [List.mem_append] at member
                rcases member with member | member
                · exact (safe mutex).2 waiter member
                · simp only [List.mem_singleton] at member
                  subst waiter
                  exact taskKnown
            · simpa [update_other state mutex queried _ same] using safe queried
  | release task mutex =>
      simp only [handle]
      split
      · exact safe queried
      · split
        · by_cases same : queried = mutex
          · subst queried
            constructor
            · simp [update]
            · intro waiter h
              apply (safe mutex).2 waiter
              simpa [update] using h
          · simpa [update_other state mutex queried _ same] using safe queried
        · rename_i next rest nonempty
          by_cases same : queried = mutex
          · subst queried
            have nextKnown : next ∈ env.tasks :=
              (safe mutex).2 next (by simp [nonempty])
            constructor
            · intro owner h
              simp [update] at h
              simpa [h] using nextKnown
            · intro waiter h
              simp [update] at h
              apply (safe mutex).2 waiter
              rw [nonempty]
              simp [h]
          · simpa [update_other state mutex queried _ same] using safe queried

def lawful : service.Preserves ParticipantsKnown where
  initial := empty_participantsKnown
  handle := handle_participantsKnown

end VKernel.Mutex
