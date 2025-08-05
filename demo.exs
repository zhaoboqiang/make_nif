#!/usr/bin/env elixir

# Demo script to test the MakeNif functions
# Run with: elixir demo.exs

# Add current directory to code path
Code.prepend_path("_build/dev/lib/make_nif/ebin")

# Start the application (to ensure NIFs are loaded)
Application.ensure_all_started(:make_nif)

IO.puts("=== MakeNif Demo ===")
build_mode = System.get_env("BUILD_MODE", "release")
IO.puts("Build mode: #{build_mode}")
IO.puts("")

# Test C NIFs
IO.puts("C NIF Tests:")
result1 = MakeNif.c_add(5, 3)
IO.puts("  c_add(5, 3) = #{result1}")
result2 = MakeNif.c_concat("Hello, ", "World!")
IO.puts("  c_concat result = #{result2}")

IO.puts("")

# Test Rust NIFs
IO.puts("Rust NIF Tests:")
result3 = MakeNif.rust_multiply(4, 5)
IO.puts("  rust_multiply(4, 5) = #{result3}")
result4 = MakeNif.rust_reverse("hello")
IO.puts("  rust_reverse result = #{result4}")

IO.puts("")

# Test Zig NIFs
IO.puts("Zig NIF Tests:")
result5 = MakeNif.zig_subtract(10, 3)
IO.puts("  zig_subtract(10, 3) = #{result5}")
result6 = MakeNif.zig_strlen("Elixir")
IO.puts("  zig_strlen result = #{result6}")

IO.puts("")
IO.puts("=== Demo Complete ===")
