# Makefile for building C, Rust, and Zig NIFs

# Build mode configuration (default: release)
BUILD_MODE ?= release

# Environment detection
ifeq ($(OS),Windows_NT)
    DETECTED_OS := Windows
    EXT := .dll
    CMAKE_GENERATOR := "Visual Studio 17 2022"
else
    DETECTED_OS := $(shell uname -s)
    ifeq ($(DETECTED_OS),Darwin)
        EXT := .dylib
        CMAKE_GENERATOR := "Unix Makefiles"
    else
        EXT := .so
        CMAKE_GENERATOR := "Unix Makefiles"
    endif
endif

# Build mode specific configurations
ifeq ($(BUILD_MODE),debug)
    CMAKE_BUILD_TYPE := Debug
    RUST_TARGET_DIR := target/debug
    ZIG_OPTIMIZE := Debug
    BUILD_SUFFIX := _debug
else
    CMAKE_BUILD_TYPE := Release
    RUST_TARGET_DIR := target/release
    ZIG_OPTIMIZE := ReleaseSafe
    BUILD_SUFFIX :=
endif

# Directories
BUILD_DIR := ./priv
C_BUILD_DIR := native/c_build_$(BUILD_MODE)
RUST_BUILD_DIR := native/rust_src/$(RUST_TARGET_DIR)
ZIG_BUILD_DIR := native/zig_build_$(BUILD_MODE)

# Output files
C_NIF := $(BUILD_DIR)/c_nif$(BUILD_SUFFIX)$(EXT)
RUST_NIF := $(BUILD_DIR)/rust_nif$(BUILD_SUFFIX)$(EXT)
ZIG_NIF := $(BUILD_DIR)/zig_nif$(BUILD_SUFFIX)$(EXT)

# Default target
all: $(C_NIF) $(RUST_NIF) $(ZIG_NIF)

# Release and debug targets
release:
	$(MAKE) BUILD_MODE=release all

debug:
	$(MAKE) BUILD_MODE=debug all

# Ensure priv directory exists
$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

# C NIF using CMake
$(C_NIF): $(BUILD_DIR) native/c_src/CMakeLists.txt native/c_src/c_nif.c
	@echo "Building C NIF ($(BUILD_MODE) mode)..."
	mkdir -p $(C_BUILD_DIR)
	cd $(C_BUILD_DIR) && cmake -G $(CMAKE_GENERATOR) -DCMAKE_BUILD_TYPE=$(CMAKE_BUILD_TYPE) ../c_src
	cd $(C_BUILD_DIR) && cmake --build . --config $(CMAKE_BUILD_TYPE)
ifeq ($(OS),Windows_NT)
	cp $(C_BUILD_DIR)/$(CMAKE_BUILD_TYPE)/c_nif$(EXT) $(C_NIF)
else
	cp $(C_BUILD_DIR)/c_nif$(EXT) $(C_NIF)
endif

# Rust NIF using Cargo
$(RUST_NIF): $(BUILD_DIR) native/rust_src/Cargo.toml native/rust_src/src/lib.rs
	@echo "Building Rust NIF ($(BUILD_MODE) mode)..."
ifeq ($(BUILD_MODE),debug)
	cd native/rust_src && cargo build
else
	cd native/rust_src && cargo build --release
endif
	cp $(RUST_BUILD_DIR)/rust_nif$(EXT) $(RUST_NIF)

# Zig NIF using Zig compiler
$(ZIG_NIF): $(BUILD_DIR) native/zig_src/build.zig native/zig_src/src/main.zig
	@echo "Building Zig NIF ($(BUILD_MODE) mode)..."
	mkdir -p $(ZIG_BUILD_DIR)
	cd native/zig_src && zig build -Doptimize=$(ZIG_OPTIMIZE)
	cp native/zig_src/zig-out/bin/zig_nif$(EXT) $(ZIG_NIF)

# Clean targets
clean: clean-c clean-rust clean-zig
	rm -rf $(BUILD_DIR)

clean-all: clean-c-all clean-rust clean-zig-all
	rm -rf $(BUILD_DIR)

clean-c:
	rm -rf $(C_BUILD_DIR)

clean-c-all:
	rm -rf native/c_build_*

clean-rust:
	cd native/rust_src && cargo clean

clean-zig:
	rm -rf native/zig_src/zig-out $(ZIG_BUILD_DIR)

clean-zig-all:
	rm -rf native/zig_src/zig-out native/zig_build_*

# Help target
help:
	@echo "Available targets:"
	@echo "  all        - Build all NIFs (default: release mode)"
	@echo "  release    - Build all NIFs in release mode"
	@echo "  debug      - Build all NIFs in debug mode"
	@echo "  clean      - Clean current build mode artifacts"
	@echo "  clean-all  - Clean all build artifacts (debug and release)"
	@echo "  help       - Show this help message"
	@echo ""
	@echo "Build modes:"
	@echo "  BUILD_MODE=release (default) - Optimized build"
	@echo "  BUILD_MODE=debug             - Debug build with symbols"
	@echo ""
	@echo "Examples:"
	@echo "  make release"
	@echo "  make debug"
	@echo "  make BUILD_MODE=debug all"

.PHONY: all release debug clean clean-all clean-c clean-c-all clean-rust clean-zig clean-zig-all help
