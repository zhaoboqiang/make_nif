const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const lib = b.addSharedLibrary(.{
        .name = "zig_nif",
        .root_source_file = b.path("src/main_simple.zig"),
        .target = target,
        .optimize = optimize,
    });

    // Find Erlang include directory
    const erl_include_dir = findErlangIncludeDir(b) orelse {
        std.debug.print("Error: Could not find Erlang include directory!\n", .{});
        std.debug.print("Please ensure:\n", .{});
        std.debug.print("1. Erlang/OTP is installed and 'erl' is in PATH\n", .{});
        std.debug.print("2. Or set ERL_INCLUDE_DIR environment variable\n", .{});
        std.debug.print("3. Or install Erlang development headers\n", .{});
        std.process.exit(1);
    };

    std.debug.print("Found Erlang include directory: {s}\n", .{erl_include_dir});

    // Use LazyPath for absolute paths
    const include_path = std.Build.LazyPath{ .cwd_relative = erl_include_dir };
    lib.addIncludePath(include_path);
    lib.linkLibC();
    b.installArtifact(lib);
}

fn findErlangIncludeDir(b: *std.Build) ?[]const u8 {
    // First try environment variable
    if (std.process.getEnvVarOwned(b.allocator, "ERL_INCLUDE_DIR")) |env_path| {
        return env_path;
    } else |_| {}

    // Try to get Erlang root directory using erl command
    if (getErlangRootDir(b)) |erl_root| {
        defer b.allocator.free(erl_root);

        // Try erts-*/include pattern
        if (findErtsIncludeDir(b, erl_root)) |erts_include| {
            return erts_include;
        }

        // Try usr/include
        const usr_include = std.fmt.allocPrint(b.allocator, "{s}/usr/include", .{erl_root}) catch return null;
        if (checkErlNifHeader(b, usr_include)) {
            return usr_include;
        } else {
            b.allocator.free(usr_include);
        }
    }

    // Fallback to common paths
    const possible_paths = [_][]const u8{
        "/usr/local/lib/erlang/usr/include",
        "/usr/lib/erlang/usr/include",
        "/opt/homebrew/lib/erlang/usr/include",
    };

    for (possible_paths) |path| {
        if (checkErlNifHeader(b, path)) {
            return b.allocator.dupe(u8, path) catch null;
        }
    }

    return null;
}

fn getErlangRootDir(b: *std.Build) ?[]const u8 {
    // Run: erl -eval "io:format(\"~s~n\", [code:root_dir()]), halt()." -noshell
    const result = std.process.Child.run(.{
        .allocator = b.allocator,
        .argv = &[_][]const u8{ "erl", "-eval", "io:format(\"~s~n\", [code:root_dir()]), halt().", "-noshell" },
    }) catch |err| {
        std.debug.print("Failed to run erl command: {}\n", .{err});
        return null;
    };

    defer b.allocator.free(result.stderr);

    if (result.term != .Exited or result.term.Exited != 0) {
        std.debug.print("erl command failed with exit code: {}\n", .{result.term});
        if (result.stderr.len > 0) {
            std.debug.print("stderr: {s}\n", .{result.stderr});
        }
        b.allocator.free(result.stdout);
        return null;
    }

    // Remove trailing newline
    const trimmed = std.mem.trim(u8, result.stdout, " \t\n\r");
    if (trimmed.len == 0) {
        std.debug.print("erl command returned empty output\n", .{});
        b.allocator.free(result.stdout);
        return null;
    }

    std.debug.print("Found Erlang root directory: {s}\n", .{trimmed});

    // Create a copy of the trimmed string
    const root_dir = b.allocator.dupe(u8, trimmed) catch {
        b.allocator.free(result.stdout);
        return null;
    };

    b.allocator.free(result.stdout);
    return root_dir;
}

fn findErtsIncludeDir(b: *std.Build, erl_root: []const u8) ?[]const u8 {
    // Try to find erts-*/include directory
    var dir = std.fs.openDirAbsolute(erl_root, .{ .iterate = true }) catch |err| {
        std.debug.print("Failed to open Erlang root directory {s}: {}\n", .{ erl_root, err });
        return null;
    };
    defer dir.close();

    var iterator = dir.iterate();
    while (iterator.next() catch null) |entry| {
        if (entry.kind != .directory) continue;
        if (!std.mem.startsWith(u8, entry.name, "erts-")) continue;

        const erts_include_path = std.fmt.allocPrint(b.allocator, "{s}{c}{s}{c}include", .{ erl_root, std.fs.path.sep, entry.name, std.fs.path.sep }) catch continue;

        std.debug.print("Checking erts include path: {s}\n", .{erts_include_path});

        if (checkErlNifHeader(b, erts_include_path)) {
            std.debug.print("Found valid erts include directory: {s}\n", .{erts_include_path});
            return erts_include_path;
        } else {
            b.allocator.free(erts_include_path);
        }
    }

    std.debug.print("No valid erts include directory found in {s}\n", .{erl_root});
    return null;
}

fn checkErlNifHeader(b: *std.Build, include_path: []const u8) bool {
    const header_path = std.fmt.allocPrint(b.allocator, "{s}{c}erl_nif.h", .{ include_path, std.fs.path.sep }) catch return false;
    defer b.allocator.free(header_path);

    std.fs.accessAbsolute(header_path, .{}) catch |err| {
        std.debug.print("Header check failed for {s}: {}\n", .{ header_path, err });
        return false;
    };

    std.debug.print("Found erl_nif.h at: {s}\n", .{header_path});
    return true;
}
