defmodule MultihashTest do
  use ExUnit.Case

  @test_data "hello world"

  describe "encode!/2" do
    test "encodes with sha2-256" do
      result = Multihash.encode!(@test_data, "sha2-256")
      assert is_binary(result)
      # sha2-256 codec prefix is <<18>>, digest size is 32
      assert <<18, 32, _digest::binary-size(32)>> = result
    end

    test "encodes with sha2-512" do
      result = Multihash.encode!(@test_data, "sha2-512")
      assert is_binary(result)
      # sha2-512 codec prefix is <<19>>, digest size is 64
      assert <<19, 64, _digest::binary-size(64)>> = result
    end

    test "encodes with sha1" do
      result = Multihash.encode!(@test_data, "sha1")
      assert is_binary(result)
      # sha1 codec prefix is <<17>>, digest size is 20
      assert <<17, 20, _digest::binary-size(20)>> = result
    end

    test "encodes with sha3-256" do
      result = Multihash.encode!(@test_data, "sha3-256")
      assert is_binary(result)
      # sha3-256 codec prefix is <<22>>, digest size is 32
      assert <<22, 32, _digest::binary-size(32)>> = result
    end

    test "encodes with sha3-512" do
      result = Multihash.encode!(@test_data, "sha3-512")
      assert is_binary(result)
      # sha3-512 codec prefix is <<20>>, digest size is 64
      assert <<20, 64, _digest::binary-size(64)>> = result
    end

    test "encodes with identity (no-op hash)" do
      result = Multihash.encode!(@test_data, "identity")
      # identity prefix is <<0>>, size is byte_size of data (11)
      assert <<0, 11, rest::binary>> = result
      assert rest == @test_data
    end

    test "encodes with sha2-256-trunc254-padded" do
      result = Multihash.encode!(@test_data, "sha2-256-trunc254-padded")
      assert is_binary(result)
      # The codec prefix for sha2-256-trunc254-padded is <<146, 32>> (varint of 0x1012)
      # digest size is 32
      assert <<146, 32, 32, _digest::binary-size(32)>> = result
    end

    test "encodes with sha2-384" do
      result = Multihash.encode!(@test_data, "sha2-384")
      assert is_binary(result)
    end

    test "raises for unsupported algorithm" do
      assert_raise ArgumentError, ~r/Unsupported hash algorithm/, fn ->
        Multihash.encode!(@test_data, "nonexistent-algo")
      end
    end
  end

  describe "encode/2" do
    test "returns {:ok, binary} on success" do
      assert {:ok, result} = Multihash.encode(@test_data, "sha2-256")
      assert is_binary(result)
    end
  end

  describe "decode/2" do
    test "decodes a sha2-256 multihash" do
      encoded = Multihash.encode!(@test_data, "sha2-256")
      {algo, size, digest} = Multihash.decode(encoded)
      assert algo == "sha2-256"
      assert size == 32
      assert byte_size(digest) == 32
      assert digest == :crypto.hash(:sha256, @test_data)
    end

    test "decodes a sha1 multihash" do
      encoded = Multihash.encode!(@test_data, "sha1")
      {algo, size, digest} = Multihash.decode(encoded)
      assert algo == "sha1"
      assert size == 20
      assert digest == :crypto.hash(:sha, @test_data)
    end

    test "decodes a sha3-256 multihash" do
      encoded = Multihash.encode!(@test_data, "sha3-256")
      {algo, size, digest} = Multihash.decode(encoded)
      assert algo == "sha3-256"
      assert size == 32
      assert digest == :crypto.hash(:sha3_256, @test_data)
    end

    test "decodes an identity multihash" do
      encoded = Multihash.encode!(@test_data, "identity")
      {algo, size, digest} = Multihash.decode(encoded)
      assert algo == "identity"
      assert size == byte_size(@test_data)
      assert digest == @test_data
    end

    test "decodes with base encoding option" do
      encoded = Multihash.encode!(@test_data, "sha2-256")
      {algo, size, base_encoded_digest} = Multihash.decode(encoded, base: :base16)
      assert algo == "sha2-256"
      assert size == 32
      # Should start with "f" (base16 prefix)
      assert String.starts_with?(base_encoded_digest, "f")
    end

    test "decodes with base58btc encoding option" do
      encoded = Multihash.encode!(@test_data, "sha2-256")
      {_algo, _size, base_encoded_digest} = Multihash.decode(encoded, base: :base58btc)
      # Should start with "z" (base58btc prefix)
      assert String.starts_with?(base_encoded_digest, "z")
    end
  end

  describe "roundtrip encode then decode" do
    for algo <- ["sha2-256", "sha2-512", "sha1", "sha3-256", "sha3-512",
                 "sha3-384", "sha3-224", "sha2-384", "identity",
                 "sha2-256-trunc254-padded"] do
      test "roundtrip with #{algo}" do
        encoded = Multihash.encode!(@test_data, unquote(algo))
        {decoded_algo, _size, _digest} = Multihash.decode(encoded)
        assert decoded_algo == unquote(algo)
      end
    end
  end

  describe "digest correctness" do
    test "sha2-256 digest matches :crypto directly" do
      expected = :crypto.hash(:sha256, @test_data)
      encoded = Multihash.encode!(@test_data, "sha2-256")
      {_, _, digest} = Multihash.decode(encoded)
      assert digest == expected
    end

    test "sha2-512 digest matches :crypto directly" do
      expected = :crypto.hash(:sha512, @test_data)
      encoded = Multihash.encode!(@test_data, "sha2-512")
      {_, _, digest} = Multihash.decode(encoded)
      assert digest == expected
    end

    test "sha2-256-trunc254-padded last byte has top 2 bits zeroed" do
      import Bitwise
      encoded = Multihash.encode!(@test_data, "sha2-256-trunc254-padded")
      {_, _, digest} = Multihash.decode(encoded)
      # Last byte should have top bit (bit 7) cleared: val band 0b11111110 == val
      last_byte = :binary.at(digest, byte_size(digest) - 1)
      assert band(last_byte, 0b00000001) == 0
    end
  end
end
