# LynxCounter

The Elixir version of `go-playground/lean/counter`, proved with
[Lynx](https://github.com/josevalim/lynx).

In Go, the Lean model was written by hand, so changing the Go code did not
re-check anything. Here Lynx translates the real code in `lib/` to Lean on every
run, so changing the code re-checks the proofs.

## Files

- `lib/lynx_counter.ex`: a counter process plus two ways to increment it:
  `:inc` (atomic) and get-then-put (lost-update race)
- `test/laws/counter_test.exs`: the laws (plain Elixir) and their Lean proofs
- `test/lynx_counter_test.exs`: ordinary tests that run the processes for real
- `lean-toolchain`: the Lean version Lynx needs (4.36.0)

## Laws

| Law | Kind | Meaning |
|---|---|---|
| `safe_never_loses_updates` | `expects:` | every interleaving ends at 2 |
| `unsafe_can_lose_an_update` | `reaches:` | some interleaving ends at 1 |
| `unsafe_ends_at_one_or_two` | `expects:` | every interleaving ends at 1 or 2 |

## Run

    mix test                 # laws + normal tests
    mix test --only laws     # laws only
    LYNX_DEBUG=lean mix test # show the time each law takes

Lean comes from mise (`mise use -g lean@4.36.0`). Lynx only needs `lake` on
PATH, so elan is not needed. The first run builds Lynx's Lean library (a few
minutes). After that, a run takes seconds.

## Notes

- `reaches:` with `Lynx.reachable_of_witness` searches runs depth-first with no
  shortcuts, so a rare outcome can time out. `expects:` with
  `Lynx.concurrent_of_check` skips orderings that cannot change the result, so it
  is much faster.
- Lynx proofs depend on the compiled code, so upgrading Elixir/OTP may break a
  proof even when the behaviour is the same.
