defmodule LynxCounter do
  @moduledoc """
  The Elixir version of `go-playground/lean/counter`.

  Elixir has no shared memory, so the counter is a process that owns the
  number. Two ways to increment it from other processes:

    * `safe_inc/1`   sends `:inc`, the counter does `n + 1` itself (atomic)
    * `unsafe_inc/1` reads the value, adds 1 in the caller, writes it back
                     (read-modify-write across messages: the classic lost update)

  `run_safe/0` and `run_unsafe/0` start a counter, let two worker processes
  increment it once each, and return the final value. The laws in
  `test/laws/counter_test.exs` are proved against THIS code, translated to Lean
  by Lynx, so changing this file re-checks the proofs.
  """

  @doc "The counter process: holds `n` and answers messages."
  def counter(n) do
    receive do
      :inc ->
        counter(n + 1)

      {:get, from} ->
        send(from, {:value, n})
        counter(n)

      {:put, value} ->
        counter(value)

      :stop ->
        :ok
    end
  end

  @doc "Atomic: the counter process does the `+ 1`."
  def safe_inc(counter), do: send(counter, :inc)

  @doc "Not atomic: get, add 1 here, put. Another process can run in between."
  def unsafe_inc(counter) do
    send(counter, {:get, self()})

    receive do
      {:value, value} -> send(counter, {:put, value + 1})
    end
  end

  @doc "Two workers call `safe_inc/1` once each. Returns the final count."
  def run_safe do
    parent = self()
    counter = spawn(fn -> counter(0) end)

    spawn(fn ->
      safe_inc(counter)
      send(parent, :done)
    end)

    spawn(fn ->
      safe_inc(counter)
      send(parent, :done)
    end)

    finish(counter)
  end

  @doc "Two workers call `unsafe_inc/1` once each. Returns the final count."
  def run_unsafe do
    parent = self()
    counter = spawn(fn -> counter(0) end)

    spawn(fn ->
      unsafe_inc(counter)
      send(parent, :done)
    end)

    spawn(fn ->
      unsafe_inc(counter)
      send(parent, :done)
    end)

    finish(counter)
  end

  # Wait for both workers, read the count, stop the counter.
  defp finish(counter) do
    receive do
      :done -> :ok
    end

    receive do
      :done -> :ok
    end

    send(counter, {:get, self()})

    receive do
      {:value, value} ->
        send(counter, :stop)
        value
    end
  end
end
