const std = @import("std");

// Direct C function declarations to avoid problematic macros
extern fn enif_make_badarg(env: ?*anyopaque) isize;
extern fn enif_get_long(env: ?*anyopaque, term: isize, lp: *c_long) c_int;
extern fn enif_make_long(env: ?*anyopaque, i: c_long) isize;
extern fn enif_inspect_binary(env: ?*anyopaque, term: isize, bin: *anyopaque) c_int;
extern fn enif_make_ulong(env: ?*anyopaque, i: c_ulong) isize;

// Basic type definitions
const ErlNifEnv = anyopaque;
const ERL_NIF_TERM = isize;

// Binary structure (simplified)
const ErlNifBinary = extern struct {
    size: usize,
    data: [*]u8,
};

// Function pointer type for NIF functions
const ErlNifFunc = extern struct {
    name: [*:0]const u8,
    arity: c_uint,
    fptr: *const fn (?*ErlNifEnv, c_int, [*c]const ERL_NIF_TERM) callconv(.C) ERL_NIF_TERM,
    flags: c_uint,
};

// Entry structure
const ErlNifEntry = extern struct {
    major: c_int,
    minor: c_int,
    name: [*:0]const u8,
    num_of_funcs: c_int,
    funcs: [*c]const ErlNifFunc,
    load: ?*const fn (?*ErlNifEnv, [*c]?*anyopaque, ERL_NIF_TERM) callconv(.C) c_int,
    reload: ?*anyopaque,
    upgrade: ?*const fn (?*ErlNifEnv, [*c]?*anyopaque, [*c]?*anyopaque, ERL_NIF_TERM) callconv(.C) c_int,
    unload: ?*const fn (?*ErlNifEnv, ?*anyopaque) callconv(.C) void,
    vm_variant: [*:0]const u8,
    options: c_uint,
    sizeof_ErlNifResourceTypeInit: usize,
    min_erts: [*:0]const u8,
};

// Zig NIF function to subtract two numbers
export fn zig_subtract(env: ?*ErlNifEnv, argc: c_int, argv: [*c]const ERL_NIF_TERM) callconv(.C) ERL_NIF_TERM {
    if (argc != 2) {
        return enif_make_badarg(env);
    }

    var a: c_long = undefined;
    var b: c_long = undefined;

    if (enif_get_long(env, argv[0], &a) == 0 or enif_get_long(env, argv[1], &b) == 0) {
        return enif_make_badarg(env);
    }

    return enif_make_long(env, a - b);
}

// Zig NIF function to calculate string length
export fn zig_strlen(env: ?*ErlNifEnv, argc: c_int, argv: [*c]const ERL_NIF_TERM) callconv(.C) ERL_NIF_TERM {
    if (argc != 1) {
        return enif_make_badarg(env);
    }

    var bin: ErlNifBinary = undefined;
    if (enif_inspect_binary(env, argv[0], &bin) == 0) {
        return enif_make_badarg(env);
    }

    return enif_make_ulong(env, @intCast(bin.size));
}

// NIF function table
const nif_funcs = [_]ErlNifFunc{
    .{ .name = "zig_subtract", .arity = 2, .fptr = zig_subtract, .flags = 0 },
    .{ .name = "zig_strlen", .arity = 1, .fptr = zig_strlen, .flags = 0 },
};

// NIF module initialization functions
export fn nif_init(env: ?*ErlNifEnv, priv_data: [*c]?*anyopaque, load_info: ERL_NIF_TERM) callconv(.C) c_int {
    _ = env;
    _ = priv_data;
    _ = load_info;
    return 0;
}

export fn nif_upgrade(env: ?*ErlNifEnv, priv_data: [*c]?*anyopaque, old_priv_data: [*c]?*anyopaque, load_info: ERL_NIF_TERM) callconv(.C) c_int {
    _ = env;
    _ = priv_data;
    _ = old_priv_data;
    _ = load_info;
    return 0;
}

export fn nif_unload(env: ?*ErlNifEnv, priv_data: ?*anyopaque) callconv(.C) void {
    _ = env;
    _ = priv_data;
}

// ERL_NIF_INIT macro equivalent - export the entry structure
export const __nif_init_export: ErlNifEntry = ErlNifEntry{
    .major = 2,
    .minor = 14,
    .name = "Elixir.MakeNif",
    .num_of_funcs = nif_funcs.len,
    .funcs = &nif_funcs,
    .load = nif_init,
    .reload = null,
    .upgrade = nif_upgrade,
    .unload = nif_unload,
    .vm_variant = "beam.vanilla",
    .options = 1,
    .sizeof_ErlNifResourceTypeInit = 0,
    .min_erts = "erts-8.0",
};
