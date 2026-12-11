defmodule LynxCounter.LawsTest do
  use ExUnit.Case, async: true
  use Lynx.Case

  # Each law is plain Elixir. Lynx translates LynxCounter (and the standard
  # library it uses) to Lean, turns each law into a theorem, and Lean's kernel
  # checks the proof. The proofs say: run every interleaving of the processes
  # (Lynx.concurrent_of_check) or find one run that gets there
  # (Lynx.reachable_of_witness), and let the kernel evaluate it (lynx_kernel).
  #
  # Same idea as go-playground/lean/counter/proof/Counter.lean, except that
  # there the model was written by hand; here it is generated from lib/.

  laws "counter" do
    # Like Go's no_lost_update: with :inc, EVERY interleaving ends at 2.
    law(safe_never_loses_updates,
      expects: LynxCounter.run_safe() == 2,
      proof: ~LEAN"""
      refine ⟨10, fun depth deep => ?_⟩
      obtain ⟨depth, rfl⟩ := Nat.exists_eq_add_of_le' deep
      exact Lynx.concurrent_of_check
        (Lynx.apply «safe_never_loses_updates:ensures/0» Erlang.program.fun_table (depth + 10))
        Lynx.Outcome.isTrue 300
        (fun _ => by lynx_kernel)
        fun _ => Lynx.Outcome.eq_of_isTrue
      """
    )

    # Like Go's lost_update: with get/put, SOME interleaving ends at 1.
    law(unsafe_can_lose_an_update,
      reaches: LynxCounter.run_unsafe() == 1,
      proof: ~LEAN"""
      refine ⟨10, fun depth deep => ?_⟩
      obtain ⟨depth, rfl⟩ := Nat.exists_eq_add_of_le' deep
      exact Lynx.reachable_of_witness
        (Lynx.apply «unsafe_can_lose_an_update:ensures/0» Erlang.program.fun_table (depth + 10))
        Lynx.Outcome.isTrue 300 (fun _ _ => 0)
        (by lynx_kernel)
        fun _ => Lynx.Outcome.eq_of_isTrue
      """
    )

    # Every interleaving ends at 1 or 2: an update can be lost, never invented.
    # (Together with the law above: 1 really happens, so it is a race.)
    law unsafe_ends_at_one_or_two,
      expects: LynxCounter.run_unsafe() in [1, 2],
      proof: ~LEAN"""
      refine ⟨10, fun depth deep => ?_⟩
      obtain ⟨depth, rfl⟩ := Nat.exists_eq_add_of_le' deep
      exact Lynx.concurrent_of_check
        (Lynx.apply «unsafe_ends_at_one_or_two:ensures/0» Erlang.program.fun_table (depth + 10))
        Lynx.Outcome.isTrue 300
        (fun _ => by lynx_kernel)
        fun _ => Lynx.Outcome.eq_of_isTrue
      """
  end
end
