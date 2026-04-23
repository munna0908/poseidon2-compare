version     = "0.1.0"
author      = "poseidon2-compare"
description = "Cross-impl Poseidon2 test vectors (Nim vs Rust)"
license     = "MIT"

bin         = @["nim_vectors"]

requires "https://github.com/logos-storage/nim-poseidon2-bn254#9a143870ad1a7be1455ef27923c2eda7bfa994a4"
