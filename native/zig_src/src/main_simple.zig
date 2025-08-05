// Simplified Zig NIF that works on Windows
// This version uses a minimal approach to avoid Windows-specific macro issues

const std = @import("std");

// Simple function that can be called from Elixir
export fn zig_add_simple(a: i32, b: i32) i32 {
    return a + b;
}

// Alternative approach: Use a stub that returns a constant
export fn zig_test() i32 {
    return 42;
}

// For now, let's create a minimal working example
// that can be extended later when the Windows NIF issues are resolved
export fn main() void {
    // This is just a placeholder to make the library compile
}
