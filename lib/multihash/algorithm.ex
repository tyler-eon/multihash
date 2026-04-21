defmodule Multihash.Algorithm do
  @moduledoc """
  A behaviour defining the contract for multihash algorithm implementations.

  The built-in algorithm modules (`Multihash.Identity`,
  `Multihash.SHA256Trunc254Padded`) implement this behaviour. External
  libraries providing additional hash algorithms should also implement it
  for consistency.

  Only a `hash/1` callback is required — multihash algorithms are one-way
  functions, so there is no corresponding "decode" step.

  ## Example

      defmodule MyApp.Blake3 do
        @behaviour Multihash.Algorithm

        @impl true
        def hash(data) when is_binary(data) do
          # ... your BLAKE3 hashing logic ...
        end
      end
  """

  @doc """
  Hashes binary data and returns the raw digest.

  The returned binary should be the raw hash digest with no prefix or length
  encoding — `Multihash.encode/2` handles wrapping it with the multicodec
  prefix and varint-encoded size.
  """
  @callback hash(data :: binary()) :: binary()
end
