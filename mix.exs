defmodule Multihash.MixProject do
  use Mix.Project

  def project do
    [
      app: :multihash,
      version: "0.1.0",
      elixir: "~> 1.18",
      description: "An Elixir implementation of the multihash specification for self-describing hash digests.",
      package: package(),
      deps: deps()
    ]
  end

  def package do
    [
      name: "multihash",
      maintainers: ["Tyler Eon"],
      licenses: ["MIT"],
      links: %{
        "GitHub" => "https://github.com/tyler-eon/multihash"
      }
    ]
  end

  defp deps do
    [
      {:multicodec, path: "../multicodec"},
      {:multibase, path: "../multibase"},
      {:varint, "~> 1.4"},
      {:ex_doc, ">= 0.0.0", only: :dev, runtime: false}
    ]
  end
end
