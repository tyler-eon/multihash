defmodule Multihash.SHA256Trunc254PaddedTest do
  use ExUnit.Case

  import Bitwise

  alias Multihash.SHA256Trunc254Padded

  test "produces a 32-byte digest" do
    digest = SHA256Trunc254Padded.hash("hello")
    assert byte_size(digest) == 32
  end

  test "last byte has the least significant bit zeroed" do
    digest = SHA256Trunc254Padded.hash("hello")
    last_byte = :binary.at(digest, 31)
    assert band(last_byte, 0b00000001) == 0
  end

  test "first 31 bytes match regular sha256" do
    sha = :crypto.hash(:sha256, "test data")
    trunc = SHA256Trunc254Padded.hash("test data")
    <<sha_head::binary-size(31), _::binary>> = sha
    <<trunc_head::binary-size(31), _::binary>> = trunc
    assert sha_head == trunc_head
  end
end
