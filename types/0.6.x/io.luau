--- @name Standard I/O
--- @global `zune.io`
--- @summary Access standard streams, pipes, growable byte buffers, the working directory, and terminal control.

type __0__ = typeof(nil);
type File = typeof(nil :: any);
type Dir = typeof(nil :: any);

--- @class
--- @summary A growable byte buffer with a read/write cursor and optional capacity limit.
---
--- ```luau
--- local arr = zune.io.createBufferArray()
--- arr:write("hello")
--- arr:seekTo(0)
--- local out = buffer.create(arr.len)
--- arr:read(out)
--- print(buffer.tostring(out)) -- "hello"
--- ```
type BufferArray = {
    --- Number of bytes currently stored (not the allocated capacity).
    len: number,
    --- Current read/write cursor position, in bytes.
    offset: number,

    --- Move the read/write cursor to `offset`, clamping to `len`.
    seekTo: (self: BufferArray, offset: number) -> (),
    --- Append `size` zero bytes to the buffer.
    --- @param size Number of zero bytes to append (does nothing when `0`).
    --- @throws [Memory Error] Throws `limit exceeded` if growing would exceed `limit`.
    grow: (self: BufferArray, size: number) -> (),
    --- Append bytes from `src` to the end without moving `offset`.
    --- @return [bytes written] Number of bytes written, or `0` if it would exceed `limit`.
    --- @return [error] `"limit exceeded"` on overflow, or `nil` on success.
    append: (self: BufferArray, src: buffer | string, srcOffset: number?, count: number?) -> (number, string?),
    --- Copy bytes starting at `offset` into `dest` and advance `offset`.
    --- @return [bytes read] Number of bytes copied.
    --- @return [error] Error message on failure, or `nil` on success.
    read: (self: BufferArray, dest: buffer, destOffset: number?, count: number?) -> (number, string?),
    --- Copy bytes starting at `offset` into `dest` without moving the cursor.
    --- @return [bytes read] Number of bytes copied, or `0` if `offset` is past `len`.
    --- @return [error] `"out of bounds"` if `offset` is past `len`, or `nil` on success.
    readPositional: (self: BufferArray, offset: number, dest: buffer, destOffset: number?, count: number?) -> (number, string?),
    --- Write bytes from `src` at the current cursor and advance `offset`.
    --- @return [bytes written] Number of bytes written, or `0` if it would exceed `limit`.
    --- @return [error] `"limit exceeded"` on overflow, or `nil` on success.
    write: (self: BufferArray, src: buffer | string, srcOffset: number?, count: number?) -> (number, string?),
    --- Write bytes from `src` at `offset` without moving the cursor, zero-filling any gap past `len`.
    --- @return [bytes written] Number of bytes written, or `0` if `offset` is past `limit`.
    --- @return [error] `"out of bounds"` if `offset` is past `limit`, or `nil` on success.
    writePositional: (self: BufferArray, offset: number, src: buffer | string, srcOffset: number?, count: number?) -> (number, string?),
    --- Remove `min(n, len)` bytes from the front of the buffer and clamp `offset` to the new length.
    dropFront: (self: BufferArray, n: number) -> (),
    --- Remove all stored bytes and reset `offset` to `0`.
    clear: (self: BufferArray) -> (),
    --- Clone the buffer into a new `BufferArray` with a copy of its bytes and `offset` reset to `0`.
    --- @throws Memory Error
    dupe: (self: BufferArray) -> BufferArray,
}

export type BufferArrayOptions = {
    --- Maximum number of bytes the buffer is allowed to store.
    --- @default 9007199254740991
    limit: number?,
    --- Initial capacity to reserve, in bytes. `len` stays `0` unless `with` is given.
    --- @default 0
    size: number?,
    --- Initial bytes to copy into the buffer. If `size` is also set, it must match the length of `with`.
    with: buffer?,
}

type IoLib = {
    --- Get a `Dir` handle for the runtime's working directory.
    --- The handle is cached on first access and does not update if the working directory changes later.
    cwd: () -> Dir,
    --- Create a connected pair of non-blocking pipe handles.
    --- Yields when called from a yieldable coroutine.
    --- @return [read end] Pipe handle for reading.
    --- @return [write end] Pipe handle for writing.
    createPipe: () -> (File, File),
    --- Create a new growable `BufferArray`.
    --- @throws [Memory Error] Throws if `size` or the length of `with` exceeds `limit`.
    createBufferArray: (opts: BufferArrayOptions?) -> BufferArray,
    --- Terminal controls for the current process.
    terminal: {
        --- Check whether `stdin`, `stdout`, and `stderr` are all TTYs.
        --- @return [is tty] `true` if all three standard streams are attached to a terminal.
        isTty: () -> boolean,
        --- Get the currently saved terminal mode.
        --- @return [mode] `"normal"` or `"raw"`.
        getCurrentMode: () -> "normal" | "raw",
        --- Switch the terminal into raw mode (termios on Unix, console mode on Windows).
        --- @return [ok] `true` if the mode change succeeded.
        enableRawMode: () -> boolean,
        --- Restore the terminal to its original mode saved before entering raw mode.
        --- @return [ok] `true` if the mode was restored.
        restoreMode: () -> boolean,
        --- Get the terminal size for `stdout`.
        --- @return [columns] Terminal width in columns.
        --- @return [rows] Terminal height in rows.
        --- @throws Terminal Error
        getSize: () -> (number, number),
    },
    --- Standard output file handle.
    stdout: File,
    --- Standard error file handle.
    stderr: File,
    --- Standard input file handle.
    stdin: File,
}

return {} :: IoLib;
