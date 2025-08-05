defmodule MakeNif do
  @moduledoc """
  A demonstration of NIFs built with different languages using elixir_make.
  """

  @on_load :load_nifs

  def load_nifs do
    # Determine which version to load (debug or release)
    nif_suffix = get_nif_suffix()

    # Load C NIF
    c_nif_path = :filename.join(:code.priv_dir(:make_nif), ~c"c_nif#{nif_suffix}")
    :erlang.load_nif(c_nif_path, 0)

    # Load Rust NIF
    rust_nif_path = :filename.join(:code.priv_dir(:make_nif), ~c"rust_nif#{nif_suffix}")
    :erlang.load_nif(rust_nif_path, 0)

    # Load Zig NIF
    zig_nif_path = :filename.join(:code.priv_dir(:make_nif), ~c"zig_nif#{nif_suffix}")
    :erlang.load_nif(zig_nif_path, 0)

    :ok
  end

  defp get_nif_suffix do
    # Check environment variable first, then Mix environment
    case System.get_env("BUILD_MODE") do
      "debug" -> "_debug"
      _ ->
        case Mix.env() do
          :dev -> "_debug"
          :test -> "_debug"
          _ -> ""
        end
    end
  end

  @doc """
  C NIF function to add two numbers.
  """
  def c_add(_a, _b), do: :erlang.nif_error(:nif_not_loaded)

  @doc """
  Rust NIF function to multiply two numbers.
  """
  def rust_multiply(_a, _b), do: :erlang.nif_error(:nif_not_loaded)

  @doc """
  Zig NIF function to subtract two numbers.
  """
  def zig_subtract(_a, _b), do: :erlang.nif_error(:nif_not_loaded)

  @doc """
  C NIF function to concatenate two strings.
  """
  def c_concat(_str1, _str2), do: :erlang.nif_error(:nif_not_loaded)

  @doc """
  Rust NIF function to reverse a string.
  """
  def rust_reverse(_str), do: :erlang.nif_error(:nif_not_loaded)

  @doc """
  Zig NIF function to calculate string length.
  """
  def zig_strlen(_str), do: :erlang.nif_error(:nif_not_loaded)
end
