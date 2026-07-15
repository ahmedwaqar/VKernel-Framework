import VKernel.Mutex

namespace VKernel.MutexExample
open VKernel VKernel.Mutex

def env : Env := { tasks := [1, 2] }

def commands : List Command :=
  [.acquire 1 7, .acquire 2 7, .release 1 7]

def result : Mutex.State × List Mutex.Event := service.run env commands empty

#eval result.1 7
#eval result.2

example : result.1 7 = ({ owner := some 2, waiters := [] } : Mutex.Slot) := by native_decide

example : result.2 =
    [.acquired 1 7, .queued 2 7, .transferred 1 2 7] := by native_decide

/-- The generic module theorem lifts the one-command preservation proof across
the whole command program. -/
example : ParticipantsKnown env result.1 := by
  exact lawful.run env commands empty (empty_participantsKnown env)

end VKernel.MutexExample
