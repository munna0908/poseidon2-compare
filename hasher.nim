
import std/options
import poseidon2                                                                                          
import poseidon2/types       # F, zero, one, HorizenLabsNew
import poseidon2/permutation # permInPlace        
import constantine/math/arithmetic 

type Poseidon2Hasher* = object                                                                            
    s0, s1, s2: F         


export Poseidon2Hasher                                                                                  
                                                                                                            
func new*(_: type Poseidon2Hasher): Poseidon2Hasher =                                                     
    result.s0 = zero; result.s1 = zero; result.s2 = zero
                                                                                                        
func updateOne(h: var Poseidon2Hasher, x: F) =                                                            
    h.s0 += x                                                                                               
    permInPlace(h.s0, h.s1, h.s2, which = HorizenLabsNew)                                                   
                                                                                                        
# matches Rust's inherent `update`                                                                        
func update*(h: var Poseidon2Hasher, xs: openArray[F]) =                                                  
    for x in xs: h.updateOne(x)                                                                             
    h.updateOne(one)   # SAFE padding                                                                       

# matches Rust's inherent `finalize`                                                                      
func finalize*(h: Poseidon2Hasher): F = h.s0
                                                                                                        
func digest*(_: type Poseidon2Hasher, xs: openArray[F]): F =                                              
    var h = Poseidon2Hasher.new()                                                                           
    h.update(xs)                                                                                            
    h.finalize()                                                                                            
                                                                                                        
# Merkle compress — no SAFE padding
func compress*(_: type Poseidon2Hasher, a, b: F): F =                                                     
    var h = Poseidon2Hasher.new()                                                                           
    h.s0 += a; h.s1 += b
    permInPlace(h.s0, h.s1, h.s2, which = HorizenLabsNew)                                                   
    h.s0                                                                                                    

# bytes → single F, little-endian (caller must ensure input fits in 254 bits)                             
func frFromBytesLE*(bytes: openArray[byte]): F =
    var padded: array[32, byte]                                                                             
    for i, b in bytes:
        padded[i] = b     # LE, zero-padded to 32                                            
    let opt = F.fromBytes(padded)                                                                           
    doAssert opt.isSome, "bytes exceed field modulus"                                                       
    opt.get  