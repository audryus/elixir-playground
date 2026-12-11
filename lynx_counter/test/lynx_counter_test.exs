defmodule LynxCounterTest do
  use ExUnit.Case, async: true

  # Ordinary tests: actually run the processes on the BEAM. They only see the
  # interleavings the scheduler happens to pick; the laws cover all of them.
  test "safe counter reaches 2" do
    for _ <- 1..1000, do: assert(LynxCounter.run_safe() == 2)
  end

  test "unsafe counter ends at 1 or 2" do
    for _ <- 1..1000, do: assert(LynxCounter.run_unsafe() in [1, 2])
  end
end
