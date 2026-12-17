--- @name Serializer/Deserializer
--- @global `zune.serde`
--- @summary Serialize, deserialize, encode, and compress data in common formats.

type __0__ = typeof(nil);
type BufferArray = typeof(nil :: any);

export type SerdeEncodeConfig = {
    --- Indentation style: `0` compact, `1` two spaces, `2` four spaces, `3` tabs.
    --- `json` and `json5` default to `0`, and `luau.encode` defaults to `2`.
    pretty_indent: number?,
    --- Starting indentation depth (`0` to `255`).
    --- @default 0
    base_indent: number?,
    --- Sort object/table keys alphabetically. Array elements keep their order.
    --- @default false
    sort: boolean?,
}

export type SerdeJsonDecodeConfig = {
    --- Decode JSON `null` as `json.null` instead of `nil` when `true`.
    --- @default false
    preserve_null: boolean?,
}

export type SerdeYamlEncodeConfig = {
    --- Number of extra leading spaces to prepend (`0` to `255`).
    --- @default 0
    base_indent: number?,
}

--- @class
--- @summary A streaming compressor that writes compressed output into a `BufferArray`.
---
--- ```luau
--- local out = zune.io.createBufferArray()
--- local stream = zune.serde.gzip.createCompressor(out)
--- stream:write("hello world")
--- stream:finish()
--- print(out.len)
--- ```
type DeflateStream = {
    --- Target `BufferArray` receiving compressed bytes.
    array: BufferArray,
    --- Compress bytes from `src` into the stream.
    --- @return [bytes read] Number of bytes read from `src`.
    --- @return [error] Error name on failure, or `nil` on success.
    write: (self: DeflateStream, src: string | buffer, srcOffset: number?, count: number?) -> (number, string?),
    --- Flush remaining compressed data and finish the stream.
    finish: (self: DeflateStream) -> (),
    --- Reset the compressor state so it can be reused for a new stream.
    reset: (self: DeflateStream) -> (),
    --- Switch the target `BufferArray` to `output`.
    swapArray: (self: DeflateStream, output: BufferArray) -> (),
}

--- @class
--- @summary A streaming decompressor that reads compressed input from a `BufferArray`.
---
--- ```luau
--- local stream = zune.serde.gzip.createDecompressor(compressed)
--- local out = buffer.create(64)
--- local n = stream:read(out)
--- print(buffer.readstring(out, 0, n))
--- stream:finish()
--- ```
type InflateStream = {
    --- Source `BufferArray` holding compressed bytes.
    array: BufferArray,
    --- Decompress bytes into `dest`.
    --- @return [bytes written] Number of decompressed bytes written.
    --- @return [error] Error name on failure, or `nil` on success.
    read: (self: InflateStream, dest: buffer, destOffset: number?, count: number?) -> (number, string?),
    --- Finish and close the decompressor stream.
    finish: (self: InflateStream) -> (),
}

type JsonEncoder = {
    --- Encode a Luau value as JSON text.
    --- A top-level `nil` encodes as `"null"`, and an empty table encodes as `[]`.
    --- Inside tables or arrays, use `json.null` (or `json5.null`) for JSON `null` values since Luau tables do not store `nil` entries.
    --- `json5` also supports `Infinity`, `-Infinity`, and `NaN`.
    --- @throws [Luau Error] Throws in `json` when encoding `inf` or `nan`.
    encode: (value: any, config: SerdeEncodeConfig?) -> string,
    --- Parse JSON text into a Luau value.
    --- Decodes `null` as `nil` unless `preserve_null` is enabled.
    --- @return [value] Decoded Luau value, or `nil` for empty input.
    decode: (json: string | buffer, offset: number?, count: number?, config: SerdeJsonDecodeConfig?) -> any,
    --- Read-only value for JSON `null` (`tostring` returns `"JsonValue.Null"`).
    --- Shared between `json` and `json5`.
    null: any,
}

type YamlInput = string | number | boolean | {[string]: YamlInput}
type YamlOutput = string | {[string]: YamlOutput}

type YamlEncoder = {
    --- Encode a Luau value as YAML text.
    --- @throws [Luau Error] Throws when encoding `inf` or `nan`.
    encode: (object: YamlInput, config: SerdeYamlEncodeConfig?) -> string,
    --- Parse YAML text into a table or string.
    --- Numbers are returned as strings.
    --- @return [value] Decoded table or string, or `nil` for empty input.
    decode: (yaml: string | buffer, offset: number?, count: number?) -> YamlOutput,
}

type FlateCompressor = {
    --- Get the max output buffer size in bytes needed to compress an input of `len` bytes.
    --- @throws [Memory Error] Throws `no space` if `len` is too large.
    calcSize: (len: number) -> number,
    --- Compress `src` into `dest`.
    --- @param level Compression level from `1` to `9`.
    --- @default_param level 6
    --- @return [bytes written] Number of compressed bytes written to `dest`.
    --- @throws [Memory Error] Throws `no space` if `dest` is too small.
    compress: (dest: buffer, destOffset: number, src: string | buffer, srcOffset: number, count: number?, level: number?) -> number,
    --- Decompress `src` into `dest`.
    --- @return [bytes written] Number of decompressed bytes written to `dest`.
    --- @throws [Memory Error] Throws `no space` if `dest` is too small.
    decompress: (dest: buffer, destOffset: number, src: string | buffer, srcOffset: number, count: number?) -> number,
    --- Create a streaming compressor that writes compressed bytes into `output`.
    --- @param level Compression level from `1` to `9`.
    --- @default_param level 6
    createCompressor: (output: BufferArray, level: number?) -> DeflateStream,
    --- Create a streaming decompressor that reads compressed bytes from `input`.
    createDecompressor: (input: BufferArray) -> InflateStream,
}

type ZstdCompressor = {
    --- Get the max output buffer size in bytes needed to compress an input of `len` bytes.
    --- @throws [Memory Error] Throws `no space` if `len` is too large.
    calcSize: (len: number) -> number,
    --- Compress `src` into `dest`.
    --- @param level Compression level from `-131072` to `22`.
    --- @default_param level 3
    --- @return [bytes written] Number of compressed bytes written to `dest`.
    --- @throws [Memory Error] Throws `no space` if `dest` is too small.
    compress: (dest: buffer, destOffset: number, src: string | buffer, srcOffset: number, count: number?, level: number?) -> number,
    --- Decompress `src` into `dest`.
    --- @return [bytes written] Number of decompressed bytes written to `dest`.
    --- @throws [Memory Error] Throws `no space` if `dest` is too small.
    decompress: (dest: buffer, destOffset: number, src: string | buffer, srcOffset: number, count: number?) -> number,
}

type SerdeLib = {
    json: JsonEncoder,
    json5: JsonEncoder,
    toml: {
        --- Encode a table as TOML text.
        --- @throws [Luau Error] Throws when encoding `inf` or `nan`.
        encode: (object: {[string]: any}) -> string,
        --- Parse TOML text into a table.
        --- @return [table] Decoded table, or `nil` for an empty string.
        --- @throws [Luau Error] Throws with the error name, line, and column on invalid TOML.
        decode: (toml: string | buffer) -> {[string]: any},
    },
    yaml: YamlEncoder,
    luau: {
        --- Encode a Luau value as valid Luau source code.
        --- A top-level `nil` encodes as `"nil"`.
        encode: (value: any, config: SerdeEncodeConfig?) -> string,
    },
    base64: {
        --- Get the exact number of bytes `encode` writes for an input of `len` bytes.
        calcSize: (len: number) -> number,
        --- Base64-encode `src` into `dest`.
        --- @return [bytes written] Number of encoded bytes written to `dest`.
        --- @throws [Memory Error] Throws `no space` if `dest` cannot hold `calcSize` bytes.
        encode: (dest: buffer, destOffset: number, src: string | buffer, srcOffset: number, count: number?) -> number,
        --- Decode Base64 data from `src` into `dest`.
        --- @return [bytes written] Number of decoded bytes written to `dest`.
        --- @throws [Memory Error] Throws `no space` if `dest` cannot hold the decoded bytes.
        decode: (dest: buffer, destOffset: number, src: string | buffer, srcOffset: number, count: number?) -> number,
    },
    gzip: FlateCompressor,
    flate: FlateCompressor,
    zlib: FlateCompressor,
    zstd: ZstdCompressor,
    lz4: {
        --- Get the max output buffer size in bytes needed to compress `len` input bytes with raw LZ4.
        --- @throws [Memory Error] Throws `no space` if `len` is too large.
        calcSize: (len: number) -> number,
        --- Compress `src` with raw LZ4 into `dest`.
        --- @return [bytes written] Number of compressed bytes written to `dest`.
        --- @throws [Memory Error] Throws `no space` if `dest` is too small.
        compress: (dest: buffer, destOffset: number, src: string | buffer, srcOffset: number, count: number?) -> number,
        --- Decompress raw LZ4 data from `src` into `dest`.
        --- @return [bytes written] Number of decompressed bytes written to `dest`.
        --- @throws [Memory Error] Throws `Failed` if the input is truncated or corrupt.
        decompress: (dest: buffer, destOffset: number, src: string | buffer, srcOffset: number, count: number?) -> number,

        --- Get the max output buffer size in bytes needed to compress `len` input bytes as an LZ4 frame.
        calcFrameSize: (len: number) -> number,
        --- Compress `src` as an LZ4 frame into `dest`.
        --- The first 4 bytes of the output store the uncompressed size.
        --- @param level Compression level (`0` or higher).
        --- @default_param level 4
        --- @return [bytes written] Number of compressed bytes written to `dest`.
        compressFrame: (dest: buffer, destOffset: number, src: string | buffer, srcOffset: number, count: number?, level: number?) -> number,
        --- Decompress an LZ4 frame from `src` into `dest`.
        --- Expects the first 4 bytes of `src` to contain the uncompressed size.
        --- @return [bytes written] Number of decompressed bytes written to `dest`.
        --- @throws [Memory Error] Throws `invalid header` if the frame header is truncated or invalid.
        decompressFrame: (dest: buffer, destOffset: number, src: string | buffer, srcOffset: number, count: number?) -> number,
    },
}

return {} :: SerdeLib;
