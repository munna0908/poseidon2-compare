import std/strutils except toHex
import std/strutils as su
import poseidon2
import poseidon2/types
import poseidon2/sponge
import poseidon2/compress as c 
import constantine/math/arithmetic
import constantine/math/io/io_bigints
import constantine/math/io/io_fields
import ./hasher.nim

proc toHexStr(f: F): string =
  ## Canonical big-endian hex (lowercase, 64 chars, no "0x" prefix).
  let bytes = f.toBytes()      # little-endian 32 bytes from nim-poseidon2/io.nim
  # Reverse to big-endian.
  var s = newStringOfCap(64)
  for i in countdown(bytes.high, 0):
    s.add(su.toHex(int(bytes[i]), 2).toLowerAscii)
  return s

proc show(label: string, f: F) =
  echo label, " = 0x", f.toHexStr()

proc fr(n: uint64): F =
  var r: F
  fromUint(r, n)
  return r

proc big(s: string): F =
  ## Parse a decimal string into `F`. Matches Rust's `Fr::from(BigUint)` for
  ## any input strictly less than the field modulus (~2^254). Fails loudly on
  ## overflow instead of silently producing a garbage Fr, so mismatches with
  ## Rust can't slip through unnoticed.
  var b: BigInt[254]
  doAssert bool(b.fromDecimal(s)),
    "big(): decimal overflows 254 bits (> field size): " & s
  doAssert bool(b < F.getModulus()),
    "big(): value is >= field modulus, would require mod-r reduction: " & s
  return F.fromBig(b)

when isMainModule:
  let bigVal = "123456789012345678901234567890"
  echo "######### Poseidon Hasher with zero initial state #########"
  
  show "digest([0])",       Poseidon2Hasher.digest(@[fr(0)])
  show "digest([1])",       Poseidon2Hasher.digest(@[fr(1)])
  show "digest([2])",       Poseidon2Hasher.digest(@[fr(2)])
  show "digest([0,1,2])",   Poseidon2Hasher.digest(@[fr(0), fr(1), fr(2)])
  show "digest([big])",     Poseidon2Hasher.digest(@[big(bigVal)])
  show "digest([big,big])", Poseidon2Hasher.digest(@[big(bigVal), big(bigVal)])

  show "compress(0,0)",    Poseidon2Hasher.compress(fr(0), fr(0))
  show "compress(1,2)",    Poseidon2Hasher.compress(fr(1), fr(2))
  show "compress(big,1)",  Poseidon2Hasher.compress(big(bigVal), fr(1))


  echo "######### Sponge with non-zero initial state #########"
  
  show "digest([0])",       Sponge.digest(@[fr(0)])
  show "digest([1])",       Sponge.digest(@[fr(1)])
  show "digest([2])",       Sponge.digest(@[fr(2)])
  show "digest([0,1,2])",   Sponge.digest(@[fr(0), fr(1), fr(2)])
  show "digest([big])",     Sponge.digest(@[big(bigVal)])
  show "digest([big,big])", Sponge.digest(@[big(bigVal), big(bigVal)])

  show "compress(0,0)",    c.compression(fr(0), fr(0))
  show "compress(1,2)",    c.compression(fr(1), fr(2))
  show "compress(big,1)",  c.compression(big(bigVal), fr(1))

  echo toHexStr(fr(1))
