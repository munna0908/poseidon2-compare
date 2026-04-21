# Poseidon2 BN254 cross-implementation harness

Two minimal programs that run the same nine Poseidon2 inputs through:

- **Rust** — `Poseidon2Bn254Hasher` from `logos-blockchain/zk/poseidon2` (wraps Espresso Jellyfish's `jf-poseidon2`).
- **Nim** — `Sponge.digest` and `compress` from `nim-poseidon2` (the durability-labs fork, fetched via nimble).

Both print canonical big-endian hex. `diff`-ing the outputs reveals byte-level divergence between the two implementations. See `ISSUE.md` for the root-cause analysis and fix plan.

## Prerequisites

- **Rust toolchain** ≥ 1.85 (a `rust-toolchain.toml` in `rust-vectors/` pins 1.94.0).
- **Nim** ≥ 2.2 and **Nimble** (`nim --version`).

All Nim and Rust dependencies are fetched automatically by `nimble` / `cargo` on first run — nothing to install by hand.

## Layout

```
poseidon2-compare/
├── README.md              # this file
├── ISSUE.md               # writeup of the incompatibility + fix plan
├── nim_vectors.nim        # Nim program (uses nim-poseidon2)
├── nim_vectors.nimble     # nimble manifest — pulls durability-labs/nim-poseidon2
├── nim.cfg                # (no path overrides; deps come from nimble)
├── rust-vectors/          # Rust binary crate
│   ├── Cargo.toml
│   ├── rust-toolchain.toml
│   └── src/main.rs
├── rust.txt               # latest Rust output
└── nim.txt                # latest Nim output
```

## Run it

### Rust

```bash
cd rust-vectors && cargo run --release
```

On first run Cargo will compile `ark-bn254`, `jf-poseidon2`, and the in-tree `logos-blockchain-poseidon2` crate. Subsequent runs are fast.

Capture output:
```bash
cd rust-vectors && cargo run --release 2>/dev/null > ../rust.txt
```

### Nim

```bash
nimble run nim_vectors
```

On first run nimble will clone `durability-labs/nim-poseidon2` (and its transitive `constantine` dependency) into its package cache. Subsequent runs skip the download.

Capture output:
```bash
nimble run nim_vectors > nim.txt
```

To point at a different `nim-poseidon2` fork (e.g. the upstream `mratsim` or `logos-storage` version), edit the `requires` line in `nim_vectors.nimble` and re-run.

### Run both and diff

```bash
cd rust-vectors && cargo run --release 2>/dev/null > ../rust.txt && cd ..
nimble run nim_vectors > nim.txt
diff rust.txt nim.txt
```

## Expected output

### Each program prints 10 lines

Nine hash operations plus one sanity check (`toHexStr` of `fr(1)` → `000…0001`).

### The diff result

All 9 hash lines differ:
```
1,9c1,9
< digest([0]) = 0x1fed118d9f4466859761f22cad078722b8c4a743b5ebe90443b2dce6bbeb7b23
...
> digest([0]) = 0x105e9eb0dfe0f5797b45ad8b4394cb3c88d51bc9c27dd953ca72b8585f659231
...
```

The final `0000…0001` sanity line is identical on both sides, confirming the shim's input/output plumbing is correct and the divergence is in the hash itself, not in the test harness.
