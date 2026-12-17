--- @name Byte/Buffer Manipulation
--- @global `zune.mem`
--- @summary Low-level byte slice operations on strings, buffers, C pointers, and memory-mapped files.
--- All offsets and returned search indexes are 0-based. Out-of-range accesses throw `access out of bounds`.

type __0__ = typeof(nil);
type CPointer = typeof(nil :: any);
type FileMemoryMap = typeof(nil :: any);

export type MemWritableSlice = buffer | CPointer | FileMemoryMap;
export type MemReadableSlice = string | buffer | CPointer | FileMemoryMap;

type MemLib = {
    --- Maximum size of a single Luau buffer, in bytes.
    MAX_SIZE: number,
    --- Get the length of `src` in bytes.
    --- @throws [Memory Error] Throws `unknown pointer size` if `src` is a pointer with no known size.
    len: (src: MemReadableSlice) -> number,
    --- Copy bytes from `src` into `dest`.
    --- @param count Number of bytes to copy. Copies up to the shorter remaining tail of `src` and `dest` when omitted.
    --- @throws [Memory Error] Throws if an explicit `count` extends past the end of `src` or `dest`.
    copy: (dest: MemWritableSlice, destOffset: number, src: MemReadableSlice, srcOffset: number, count: number?) -> (),
    --- Slice a byte range of `src` as a buffer.
    --- @return [slice] Buffer slice, or `src` itself without copying when `src` is a buffer, `offset` is `0`, and the range covers the entire buffer.
    slice: (src: MemReadableSlice, offset: number, count: number?) -> buffer,
    --- Copy a byte range of `src` into a newly allocated buffer.
    sliceCopy: (src: MemReadableSlice, offset: number, count: number?) -> buffer,
    --- Compare a byte range of `a` with a byte range of `b`.
    --- Returns `false` if only one side is out of range.
    --- @param count Number of bytes to compare. Compares the remaining tails of both slices (including lengths) when omitted.
    --- @throws [Memory Error] Throws `access out of bounds` if both ranges are out of bounds.
    eqlSlice: (a: MemReadableSlice, aOffset: number, b: MemReadableSlice, bOffset: number, count: number?) -> boolean,
    --- Check whether `a` and `b` have the same length and identical bytes.
    eql: (a: MemReadableSlice, b: MemReadableSlice) -> boolean,
    --- Check whether `slice` starts with `needle`.
    startsWith: (slice: MemReadableSlice, needle: MemReadableSlice) -> boolean,
    --- Check whether `slice` ends with `needle`.
    endsWith: (slice: MemReadableSlice, needle: MemReadableSlice) -> boolean,
    --- Trim any bytes in `values_to_strip` from both ends of `src` into a new buffer.
    trim: (src: MemReadableSlice, values_to_strip: MemReadableSlice) -> buffer,
    --- Trim leading bytes in `values_to_strip` from `src` into a new buffer.
    trimStart: (src: MemReadableSlice, values_to_strip: MemReadableSlice) -> buffer,
    --- Trim trailing bytes in `values_to_strip` from `src` into a new buffer.
    trimEnd: (src: MemReadableSlice, values_to_strip: MemReadableSlice) -> buffer,
    --- Find the first occurrence of `needle` in `src`.
    --- @param needle Bytes to search for. An empty `needle` matches at index `0`.
    --- @return [index] 0-based byte index of the match, or `nil` if not found.
    find: (src: MemReadableSlice, needle: MemReadableSlice) -> number?,
    --- Search `src` starting at `offset` for `needle`.
    --- @param needle Bytes to search for. An empty `needle` matches at `offset`.
    --- @param count Maximum bytes to search. Searches through the end of `src` when omitted.
    --- @return [index] 0-based byte index from the start of `src`, or `nil` if not found.
    findPos: (src: MemReadableSlice, offset: number, needle: MemReadableSlice, count: number?) -> number?,
    --- Find the last occurrence of `needle` in `src`.
    --- @param needle Bytes to search for. An empty `needle` matches at the length of `src`.
    --- @return [index] 0-based byte index of the match, or `nil` if not found.
    findLast: (src: MemReadableSlice, needle: MemReadableSlice) -> number?,
    --- Find the first occurrence of byte `char` in `src`.
    --- @return [index] 0-based byte index of the match, or `nil` if not found.
    findScalar: (src: MemReadableSlice, char: number) -> number?,
    --- Search `src` starting at `offset` for byte `char`.
    --- @param count Maximum bytes to search. Searches through the end of `src` when omitted.
    --- @return [index] 0-based byte index from the start of `src`, or `nil` if not found.
    findScalarPos: (src: MemReadableSlice, offset: number, char: number, count: number?) -> number?,
    --- Find the last occurrence of byte `char` in `src`.
    --- @return [index] 0-based byte index of the match, or `nil` if not found.
    findScalarLast: (src: MemReadableSlice, char: number) -> number?,
    --- Find the first byte in `src` that appears in `needle`.
    --- @return [index] 0-based byte index of the match, or `nil` if none match.
    findAny: (src: MemReadableSlice, needle: MemReadableSlice) -> number?,
    --- Search `src` starting at `offset` for any byte in `needle`.
    --- @param count Maximum bytes to search. Searches through the end of `src` when omitted.
    --- @return [index] 0-based byte index from the start of `src`, or `nil` if none match.
    findAnyPos: (src: MemReadableSlice, offset: number, needle: MemReadableSlice, count: number?) -> number?,
    --- Find the last byte in `src` that appears in `needle`.
    --- @return [index] 0-based byte index of the match, or `nil` if none match.
    findAnyLast: (src: MemReadableSlice, needle: MemReadableSlice) -> number?,
    --- Find the first byte in `src` that does not appear in `needle`.
    --- @return [index] 0-based byte index of the first non-matching byte, or `nil` if every byte matches.
    findNone: (src: MemReadableSlice, needle: MemReadableSlice) -> number?,
    --- Search `src` starting at `offset` for any byte not in `needle`.
    --- @param count Maximum bytes to search. Searches through the end of `src` when omitted.
    --- @return [index] 0-based byte index from the start of `src`, or `nil` if every byte matches.
    findNonePos: (src: MemReadableSlice, offset: number, needle: MemReadableSlice, count: number?) -> number?,
    --- Find the last byte in `src` that does not appear in `needle`.
    --- @return [index] 0-based byte index of the last non-matching byte, or `nil` if every byte matches.
    findNoneLast: (src: MemReadableSlice, needle: MemReadableSlice) -> number?,
    --- Find the first byte where `src` and `needle` differ.
    --- @return [index] 0-based byte index of the first difference, the length of the shorter slice if one is a prefix of the other, or `nil` if equal.
    findDiff: (src: MemReadableSlice, needle: MemReadableSlice) -> number?,
    --- Find the first byte where the two byte ranges differ.
    --- @return [index] 0-based byte index in `src` of the first difference, or `nil` if equal.
    findDiffPos: (src: MemReadableSlice, offset: number, needle: MemReadableSlice, needleOffset: number?, count: number?) -> number?,
    --- Find the 0-based index of the largest byte in the slice range.
    --- @default_param offset 0
    --- @throws [Memory Error] Throws `cannot find max of empty slice` if the range is empty.
    findMax: (src: MemReadableSlice, offset: number?, count: number?) -> number,
    --- Find the 0-based index of the smallest byte in the slice range.
    --- @default_param offset 0
    --- @throws [Memory Error] Throws `cannot find min of empty slice` if the range is empty.
    findMin: (src: MemReadableSlice, offset: number?, count: number?) -> number,
    --- Find the indexes of the smallest and largest bytes in the slice range.
    --- @default_param offset 0
    --- @return [min index] 0-based index of the smallest byte.
    --- @return [max index] 0-based index of the largest byte.
    --- @throws [Memory Error] Throws `cannot find min/max of empty slice` if the range is empty.
    findMinMax: (src: MemReadableSlice, offset: number?, count: number?) -> (number, number),
    --- Strip `prefix` from the start of `src`.
    --- @return [rest] Remaining bytes as a new buffer, or `nil` if `src` does not start with `prefix`.
    cutPrefix: (src: MemReadableSlice, prefix: MemReadableSlice) -> buffer?,
    --- Strip `suffix` from the end of `src`.
    --- @return [rest] Remaining bytes as a new buffer, or `nil` if `src` does not end with `suffix`.
    cutSuffix: (src: MemReadableSlice, suffix: MemReadableSlice) -> buffer?,
    --- Split `src` at the first occurrence of `needle`.
    --- @param needle Separator bytes. An empty `needle` matches at index `0`.
    --- @return [before] Bytes before `needle`, or `nil` if not found.
    --- @return [after] Bytes after `needle`, or `nil` if not found.
    cut: (src: MemReadableSlice, needle: MemReadableSlice) -> (buffer?, buffer?),
    --- Split `src` at the last occurrence of `needle`.
    --- @param needle Separator bytes. An empty `needle` matches at the end of `src`.
    --- @return [before] Bytes before `needle`, or `nil` if not found.
    --- @return [after] Bytes after `needle`, or `nil` if not found.
    cutLast: (src: MemReadableSlice, needle: MemReadableSlice) -> (buffer?, buffer?),
    --- Split `src` at the first occurrence of byte `char`.
    --- @return [before] Bytes before `char`, or `nil` if not found.
    --- @return [after] Bytes after `char`, or `nil` if not found.
    cutScalar: (src: MemReadableSlice, char: number) -> (buffer?, buffer?),
    --- Split `src` at the last occurrence of byte `char`.
    --- @return [before] Bytes before `char`, or `nil` if not found.
    --- @return [after] Bytes after `char`, or `nil` if not found.
    cutScalarLast: (src: MemReadableSlice, char: number) -> (buffer?, buffer?),
    --- Replace every occurrence of byte `char` in the slice range with `replacement` in place.
    --- @default_param offset 0
    replaceScalar: (src: MemWritableSlice, char: number, replacement: number, offset: number?, count: number?) -> (),
    --- Get the value of the largest byte (`0`-`255`) in the slice range.
    --- @default_param offset 0
    --- @throws [Memory Error] Throws `cannot find max of empty slice` if the range is empty.
    max: (src: MemReadableSlice, offset: number?, count: number?) -> number,
    --- Get the value of the smallest byte (`0`-`255`) in the slice range.
    --- @default_param offset 0
    --- @throws [Memory Error] Throws `cannot find min of empty slice` if the range is empty.
    min: (src: MemReadableSlice, offset: number?, count: number?) -> number,
    --- Reverse the bytes in the slice range in place.
    --- @default_param offset 0
    reverse: (src: MemWritableSlice, offset: number?, count: number?) -> (),
    --- Rotate the bytes in the slice range left by `amount` positions in place.
    --- @example
    --- - `[1, 2, 3, 4, 5]` rotated by `2` -> `[3, 4, 5, 1, 2]`
    --- @default_param offset 0
    rotate: (src: MemWritableSlice, amount: number, offset: number?, count: number?) -> (),
    --- Fill the slice range with the byte `value`.
    --- @default_param offset 0
    set: (dest: MemWritableSlice, value: number, offset: number?, count: number?) -> (),
    --- Read two native-endian 32-bit floats (8 bytes) as a vector with `z = 0`.
    --- @default_param offset 0
    readvectorf32x2: (src: MemReadableSlice, offset: number?) -> vector,
    --- Read three native-endian 32-bit floats (12 bytes) as a vector.
    --- @default_param offset 0
    readvectorf32x3: (src: MemReadableSlice, offset: number?) -> vector,
    --- Write the `x` and `y` values of `vec` as two native-endian 32-bit floats (8 bytes).
    --- @default_param offset 0
    writevectorf32x2: (dest: MemWritableSlice, offset: number?, vec: vector) -> (),
    --- Write the `x`, `y`, and `z` values of `vec` as three native-endian 32-bit floats (12 bytes).
    --- @default_param offset 0
    writevectorf32x3: (dest: MemWritableSlice, offset: number?, vec: vector) -> (),
    --- Read a little-endian unsigned 64-bit integer as a Luau number.
    --- @default_param offset 0
    --- @throws [Memory Error] Throws `integer overflow` if the value exceeds Luau's exact 53-bit integer range.
    readu64: (src: MemReadableSlice, offset: number?) -> number,
    --- Write a little-endian unsigned 64-bit integer.
    --- @param value Unsigned integer that fits within 53 bits.
    --- @default_param offset 0
    writeu64: (dest: MemWritableSlice, offset: number?, value: number) -> (),
    --- Read a little-endian signed 64-bit integer as a Luau number.
    --- @default_param offset 0
    --- @throws [Memory Error] Throws `integer overflow` if the value does not fit exactly in a Luau number.
    readi64: (src: MemReadableSlice, offset: number?) -> number,
    --- Write a little-endian signed 64-bit integer.
    --- @param value Signed integer that fits exactly in a Luau number.
    --- @default_param offset 0
    writei64: (dest: MemWritableSlice, offset: number?, value: number) -> (),
    --- Read a little-endian 16-bit half-precision float (`f16`).
    --- @default_param offset 0
    readf16: (src: MemReadableSlice, offset: number?) -> number,
    --- Write a little-endian 16-bit half-precision float (`f16`).
    --- @default_param offset 0
    writef16: (dest: MemWritableSlice, offset: number?, value: number) -> (),
    --- Read a little-endian bfloat16 float.
    --- @default_param offset 0
    readbf16: (src: MemReadableSlice, offset: number?) -> number,
    --- Write a little-endian bfloat16 float.
    --- @default_param offset 0
    writebf16: (dest: MemWritableSlice, offset: number?, value: number) -> (),
}

return {} :: MemLib;
