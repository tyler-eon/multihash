defmodule Multihash.Identity do
  @moduledoc """
  The "identity" multihash algorithm is a no-op, meaning "do not hash the binary data."
  """

  @behaviour Multihash.Algorithm

  @doc """
  Returns the data unchanged.
  """
  @impl true
  def hash(data), do: data
end
