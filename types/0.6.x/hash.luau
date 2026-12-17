--- @name Hashing
--- @global `zune.hash`
--- @summary Fast non-cryptographic checksums and 32-bit hashes.
--- For cryptographic hashes, see [crypto](/docs/v0.6.x/api/crypto).

type __0__ = typeof(nil);
type File = typeof(nil :: any);
type Dir = typeof(nil :: any);

type HashLib = {
    --- Get the CRC-32 checksum of `data`.
    --- @param crc Previous checksum to continue hashing across chunks.
    crc32: (data: string | buffer, crc: number?) -> number,
    --- Get the CRC-32C (Castagnoli) checksum of `data`.
    --- @param crc Previous checksum to continue hashing across chunks.
    crc32c: (data: string | buffer, crc: number?) -> number,
    --- Get the Adler-32 checksum of `data`.
    --- @param sum Previous checksum to continue hashing across chunks.
    adler32: (data: string | buffer, sum: number?) -> number,
    --- Get the 32-bit FNV-1a hash of `data`.
    --- @param sum Previous hash to continue hashing across chunks.
    fnv1a32: (data: string | buffer, sum: number?) -> number,
    --- Get the 32-bit xxHash of `data`.
    --- @default_param seed 0
    xxhash32: (data: string | buffer, seed: number?) -> number,
    --- Get the 32-bit MurmurHash3 of `data`.
    --- @default_param seed 0
    murmur32: (data: string | buffer, seed: number?) -> number,
    --- Get the 32-bit CityHash of `data`.
    cityhash32: (data: string | buffer) -> number,
}

return {} :: HashLib;
