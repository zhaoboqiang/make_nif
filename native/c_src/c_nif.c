#include <erl_nif.h>
#include <string.h>
#include <stdlib.h>

// C NIF function to add two numbers
static ERL_NIF_TERM c_add(ErlNifEnv* env, int argc, const ERL_NIF_TERM argv[]) {
    long a, b;
    
    if (argc != 2) {
        return enif_make_badarg(env);
    }
    
    if (!enif_get_long(env, argv[0], &a) || !enif_get_long(env, argv[1], &b)) {
        return enif_make_badarg(env);
    }
    
    return enif_make_long(env, a + b);
}

// C NIF function to concatenate two strings
static ERL_NIF_TERM c_concat(ErlNifEnv* env, int argc, const ERL_NIF_TERM argv[]) {
    ErlNifBinary bin1, bin2, result;
    
    if (argc != 2) {
        return enif_make_badarg(env);
    }
    
    if (!enif_inspect_binary(env, argv[0], &bin1) || 
        !enif_inspect_binary(env, argv[1], &bin2)) {
        return enif_make_badarg(env);
    }
    
    size_t total_len = bin1.size + bin2.size;
    if (!enif_alloc_binary(total_len, &result)) {
        return enif_make_atom(env, "error");
    }
    
    memcpy(result.data, bin1.data, bin1.size);
    memcpy(result.data + bin1.size, bin2.data, bin2.size);
    
    return enif_make_binary(env, &result);
}

// NIF function declarations
static ErlNifFunc nif_funcs[] = {
    {"c_add", 2, c_add},
    {"c_concat", 2, c_concat}
};

// NIF module initialization
ERL_NIF_INIT(Elixir.MakeNif, nif_funcs, NULL, NULL, NULL, NULL)
