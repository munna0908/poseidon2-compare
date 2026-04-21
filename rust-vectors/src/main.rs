use ark_bn254::Fr;
use ark_ff::{BigInteger, PrimeField};
use logos_blockchain_poseidon2::{Digest, Poseidon2Bn254Hasher as H};
use num_bigint::BigUint;

fn to_hex(f: Fr) -> String {
    // Canonical big-endian, zero-padded to 64 hex chars (256 bits).
    let bytes = f.into_bigint().to_bytes_be();
    let mut s = String::with_capacity(64);
    // Pad with leading zeros if the BE representation is short.
    for _ in bytes.len()..32 {
        s.push_str("00");
    }
    for b in bytes {
        s.push_str(&format!("{:02x}", b));
    }
    s
}

fn show(label: &str, f: Fr) {
    println!("{label} = 0x{}", to_hex(f));
}

fn fr(n: u64) -> Fr {
    Fr::from(n)
}

fn big(s: &str) -> Fr {
    let b = BigUint::parse_bytes(s.as_bytes(), 10).unwrap();
    Fr::from(b)
}

fn main() {
    let big_val = "123456789012345678901234567890";

    show("digest([0])",       <H as Digest>::digest(&[fr(0)]));
    show("digest([1])",       <H as Digest>::digest(&[fr(1)]));
    show("digest([2])",       <H as Digest>::digest(&[fr(2)]));
    show("digest([0,1,2])",   <H as Digest>::digest(&[fr(0), fr(1), fr(2)]));
    show("digest([big])",     <H as Digest>::digest(&[big(big_val)]));
    show("digest([big,big])", <H as Digest>::digest(&[big(big_val), big(big_val)]));

    show("compress(0,0)",     <H as Digest>::compress(&[fr(0), fr(0)]));
    show("compress(1,2)",     <H as Digest>::compress(&[fr(1), fr(2)]));
    show("compress(big,1)",   <H as Digest>::compress(&[big(big_val), fr(1)]));

    println!("{}", to_hex(Fr::from(1u64)))
}
