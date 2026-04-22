defmodule Multihash.MixProject do
  use Mix.Project

  @version "0.1.0"
  @source_url "https://github.com/tyler-eon/multihash"

  def project do
    [
      app: :multihash,
      version: @version,
      elixir: "~> 1.18",
      description: "An Elixir implementation of the multihash specification for self-describing hash digests.",
      package: package(),
      deps: deps(),
      docs: docs(),
      source_url: @source_url
    ]
  end

  def package do
    [
      name: "multihash_ex",
      maintainers: ["Tyler Eon"],
      licenses: ["MPL-2.0"],
      links: %{
        "GitHub" => @source_url
      },
      files: ~w(lib .formatter.exs mix.exs README.md LICENSE)
    ]
  end

  defp docs do
    [
      main: "readme",
      name: "Multihash",
      source_ref: "v#{@version}",
      source_url: @source_url,
      extras: ["README.md", "LICENSE"]
    ]
  end

  defp deps do
    [
      {:multicodec, "~> 0.1", hex: :multicodec_ex},
      {:varint, "~> 1.4"},
      {:ex_doc, ">= 0.0.0", only: :dev, runtime: false}
    ]
  end
end
