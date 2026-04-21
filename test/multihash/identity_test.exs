defmodule Multihash.IdentityTest do
  use ExUnit.Case

  alias Multihash.Identity

  test "hash returns data unchanged" do
    assert Identity.hash("hello") == "hello"
    assert Identity.hash(<<1, 2, 3>>) == <<1, 2, 3>>
  end
end
