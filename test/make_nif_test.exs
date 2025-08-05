defmodule MakeNifTest do
  use ExUnit.Case
  doctest MakeNif

  test "C NIF add function" do
    assert MakeNif.c_add(5, 3) == 8
    assert MakeNif.c_add(-2, 7) == 5
    assert MakeNif.c_add(0, 0) == 0
  end

  test "C NIF concat function" do
    assert MakeNif.c_concat("Hello, ", "World!") == "Hello, World!"
    assert MakeNif.c_concat("", "test") == "test"
    assert MakeNif.c_concat("test", "") == "test"
  end

  test "Rust NIF multiply function" do
    assert MakeNif.rust_multiply(4, 5) == 20
    assert MakeNif.rust_multiply(-3, 4) == -12
    assert MakeNif.rust_multiply(0, 100) == 0
  end

  test "Rust NIF reverse function" do
    assert MakeNif.rust_reverse("hello") == "olleh"
    assert MakeNif.rust_reverse("Elixir") == "rixilE"
    assert MakeNif.rust_reverse("") == ""
  end

  test "Zig NIF subtract function" do
    assert MakeNif.zig_subtract(10, 3) == 7
    assert MakeNif.zig_subtract(5, 8) == -3
    assert MakeNif.zig_subtract(0, 0) == 0
  end

  test "Zig NIF strlen function" do
    assert MakeNif.zig_strlen("hello") == 5
    assert MakeNif.zig_strlen("") == 0
    assert MakeNif.zig_strlen("Elixir is awesome!") == 18
  end
end
