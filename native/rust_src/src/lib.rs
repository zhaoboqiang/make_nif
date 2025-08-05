use rustler::{Atom, Binary, Env, NifResult, Term};

// Rust NIF function to multiply two numbers
#[rustler::nif]
fn rust_multiply(a: i64, b: i64) -> i64 {
    a * b
}

// Rust NIF function to reverse a string
#[rustler::nif]
fn rust_reverse(input: Binary) -> NifResult<String> {
    let input_str = std::str::from_utf8(&input)
        .map_err(|_| rustler::Error::BadArg)?;
    
    Ok(input_str.chars().rev().collect())
}

// Initialize the NIF module
rustler::init!("Elixir.MakeNif", [rust_multiply, rust_reverse]);
