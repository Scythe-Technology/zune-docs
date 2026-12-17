--- @name File System
--- @global `zune.fs`
--- @summary Access the file system, path utilities, embedded assets, and file watchers.

type __0__ = typeof(nil);
type CPointer = typeof(nil :: any);

export type DescriptorKind =
    | "block_device"
    | "character_device"
    | "directory"
    | "named_pipe"
    | "sym_link"
    | "file"
    | "unix_domain_socket"
    | "whiteout"
    | "door"
    | "event_port"
    | "unknown"

export type FileWatchEvent =
    | "created"
    | "deleted"
    | "modified"
    | "renamed"
    | "moved"
    | "metadata"

export type DirectoryEntry = {
    name: string,
    kind: DescriptorKind,
}

export type DescriptorStat = {
    kind: DescriptorKind,
    --- File permission bits.
    mode: number,
    inode: number,
    --- Number of hard links pointing to this entry.
    nlink: number,
    --- Preferred I/O block size, in bytes.
    block_size: number,
    --- Last metadata change timestamp, in nanoseconds.
    changed_at: number,
    --- Last modification timestamp, in nanoseconds.
    modified_at: number,
    --- Last access timestamp, in nanoseconds.
    accessed_at: number,
    --- Size of the entry, in bytes.
    size: number,
}

export type OpenDirOptions = {
    --- Enable iterating entries with `Dir:iterate`.
    iterate: boolean?,
    --- Follow symbolic links when opening the directory.
    --- @default true
    follow_symlinks: boolean?,
}

export type OpenFileOptions = {
    --- Access mode: `"r"` (read), `"w"` (write), or `"rw"` (read/write).
    --- Defaults to read-only.
    mode: string?,
    --- Follow symbolic links when opening the file.
    --- @default true
    follow_symlinks: boolean?,
    --- Allow opening a directory path as a file descriptor.
    --- @default true
    allow_directory: boolean?,
    --- Open the descriptor in non-blocking mode.
    --- @default true
    nonblocking: boolean?,
    --- Open a path-only descriptor without read or write access to file contents.
    path_only: boolean?,
    --- Allow opening a terminal device.
    allow_ctty: boolean?,
    --- Prevent paths from resolving outside this directory.
    resolve_beneath: boolean?,
}

export type CreateFileOptions = {
    --- Open the created file for reading as well as writing.
    --- @default false
    read: boolean?,
    --- Clear the file to 0 bytes if it already exists.
    --- @default true
    truncate: boolean?,
    --- Fail if a file already exists at the target path.
    --- @default false
    exclusive: boolean?,
    --- Open the descriptor in non-blocking mode.
    --- @default false
    nonblocking: boolean?,
    --- Prevent paths from resolving outside this directory.
    resolve_beneath: boolean?,
    --- File permission bits. Defaults to the platform's default file mode.
    permissions: number?,
}

export type CopyFileOptions = {
    --- Permission bits to apply to the copied file.
    permissions: number?,
    --- Create missing parent directories at the destination.
    make_path: boolean?,
    --- Overwrite the destination file if it already exists.
    --- @default true
    replace: boolean?,
}

export type FileResolveOptions = {
    --- Follow symbolic links when resolving the path.
    --- Defaults to `true` for most operations, and `false` for `hardLink`.
    follow_symlinks: boolean?,
}

export type CreateSymLinkOptions = {
    --- Required on Windows when the symlink target is a directory.
    is_directory: boolean?,
}

export type DirAccessOptions = {
    --- Follow symbolic links when checking access.
    --- @default true
    follow_symlinks: boolean?,
    --- Require read permission when `true`. Omitted skips this check.
    read: boolean?,
    --- Require write permission when `true`. Omitted skips this check.
    write: boolean?,
    --- Require execute permission when `true`. Omitted skips this check.
    execute: boolean?,
}

export type CreateTempDirOptions = {
    --- Automatically remove the temporary directory when the handle is closed.
    cleanup: boolean?,
    --- Enable iterating entries with `Dir:iterate`.
    iterate: boolean?,
}

export type FileMemoryMapOptions = {
    --- Number of bytes to map. Defaults to the rest of the file from `offset`.
    len: number?,
    --- Starting file offset in bytes. Must be a multiple of the system page size.
    --- @default 0
    offset: number?,
    --- Allow reading from the mapping.
    --- @default true
    read: boolean?,
    --- Allow writing to the mapping.
    --- @default false
    write: boolean?,
    --- Load mapped pages into memory upfront when created.
    --- @default true
    populate: boolean?,
}

--- @class
--- @summary Iterates over the entries of a directory opened with `iterate = true`.
---
--- ```luau
--- local dir = zune.io.cwd():openDir(".", { iterate = true })
--- local iter = dir:iterate()
--- while true do
---     local entry = iter:next()
---     if not entry then
---         break
---     end
---     print(entry.name, entry.kind)
--- end
--- iter:close()
--- dir:close()
--- ```
type DirIterator = {
    --- Get the next directory entry.
    --- @return [entry] Next directory entry, or `nil` when all entries have been read.
    --- @throws IO Error
    next: (self: DirIterator) -> DirectoryEntry?,
    close: (self: DirIterator) -> (),
}

--- @class
--- @summary Base handle representing an open file or directory descriptor.
---
--- ```luau
--- local file = zune.io.cwd():openFile("zune.toml")
--- local st = file:stat()
--- print(st.kind, st.size)
--- file:close()
--- ```
type Descriptor = {
    --- Update the descriptor's permission bits.
    --- @param mode Permission bits.
    --- @throws IO Error
    setPermissions: (self: Descriptor, mode: number) -> (),
    --- Update the descriptor's owner and group IDs.
    --- @param owner User ID.
    --- @param group Group ID.
    --- @throws IO Error
    setOwner: (self: Descriptor, owner: number, group: number) -> (),
    --- Write the resolved absolute path of this descriptor into `dest`.
    --- @return [bytes written] Number of bytes written, or `0` if `dest` is too small.
    --- @throws IO Error
    realPath: (self: Descriptor, dest: buffer, destOffset: number?, count: number?) -> number,
    --- Get file info and nanosecond timestamps for this descriptor.
    --- @throws IO Error
    stat: (self: Descriptor) -> DescriptorStat,
    --- @throws IO Error
    close: (self: Descriptor) -> (),
}

--- @class
--- @summary A memory-mapped region of an open file.
---
--- ```luau
--- local file = zune.io.cwd():openFile("data.bin")
--- local map = file:mmap()
--- local buf = buffer.create(map.len)
--- map:readPositional(0, buf)
--- map:close()
--- file:close()
--- ```
type FileMemoryMap = {
    --- Mapped length in bytes, or `0` once closed.
    len: number,
    --- Starting file offset in bytes.
    offset: number,
    open: boolean,

    --- Copy bytes starting at `offset` in the mapping into `dest`.
    --- @return [bytes read] Number of bytes copied.
    --- @return [error] Error name on failure, or `nil` on success.
    readPositional: (self: FileMemoryMap, offset: number, dest: buffer, destOffset: number?, count: number?) -> (number, string?),
    --- Write bytes from `src` starting at `offset` in the mapping.
    --- @return [bytes written] Number of bytes written.
    --- @return [error] Error name on failure, or `nil` on success.
    writePositional: (self: FileMemoryMap, offset: number, src: buffer | string, srcOffset: number?, count: number?) -> (number, string?),
    --- Flush changes in the mapping back to disk.
    --- @throws IO Error
    sync: (self: FileMemoryMap) -> (),
    --- Reload the mapping to pick up external changes to the file.
    --- @throws IO Error
    refresh: (self: FileMemoryMap) -> (),
    --- Resize the mapping to `len` bytes.
    --- @param len New mapping length in bytes. Must be greater than `0`.
    --- @throws IO Error
    setLength: (self: FileMemoryMap, len: number) -> (),
    --- Get a `CPointer` to the start of the mapped memory region.
    --- @throws IO Error
    ptr: (self: FileMemoryMap) -> CPointer,
    --- Unmap the memory region and close the handle.
    close: (self: FileMemoryMap) -> (),
}

--- @class Descriptor
--- @summary An open handle to a regular file or pipe.
---
--- ```luau
--- local dir = zune.fs.createTempDir({ cleanup = true })
--- local file = dir:createFile("hello.txt", { read = true })
--- file:writePositional(0, "hello")
--- local buf = buffer.create(5)
--- file:readPositional(0, buf)
--- print(buffer.tostring(buf)) -- "hello"
--- file:close()
--- dir:close()
--- ```
type File = {
    --- Get the file size in bytes.
    --- @throws IO Error
    size: (self: File) -> number,
    --- Resize the file to `size` bytes, shrinking or zero-filling it as needed.
    --- @param size Target size in bytes.
    --- @throws IO Error
    setSize: (self: File, size: number) -> (),
    --- Set the file's last-accessed and last-modified timestamps, in nanoseconds.
    --- @throws IO Error
    setTimestamps: (self: File, accessedTime: number, modifiedTime: number) -> (),

    --- Read streaming data from a pipe into `dest`.
    --- @return [bytes read] Number of bytes read, or `0` on EOF or error.
    --- @return [error] Error name on failure, or `nil` on success.
    --- @throws [IO Error] Throws on regular files. Use `readPositional` instead.
    read: (self: File, dest: buffer, destOffset: number?, count: number?) -> (number, string?),
    --- Read bytes from a regular file at `offset` into `dest`.
    --- @return [bytes read] Number of bytes read, or `0` on EOF or error.
    --- @return [error] Error name on failure, or `nil` on success.
    --- @throws [IO Error] Throws on pipes. Use `read` instead.
    readPositional: (self: File, offset: number, dest: buffer, destOffset: number?, count: number?) -> (number, string?),
    --- Write streaming data from `src` to a pipe.
    --- @return [bytes written] Number of bytes written, or `0` on error.
    --- @return [error] Error name on failure, or `nil` on success.
    --- @throws [IO Error] Throws on regular files. Use `writePositional` instead.
    write: (self: File, src: string | buffer, srcOffset: number?, count: number?) -> (number, string?),
    --- Write bytes from `src` to a regular file at `offset`.
    --- @return [bytes written] Number of bytes written, or `0` on error.
    --- @return [error] Error name on failure, or `nil` on success.
    --- @throws [IO Error] Throws on pipes. Use `write` instead.
    writePositional: (self: File, offset: number, src: string | buffer, srcOffset: number?, count: number?) -> (number, string?),
    --- Lock or change the lock mode on the file.
    --- @default_param lockMode "exclusive"
    --- @return [locked] `true` if the lock succeeded.
    --- @throws IO Error
    lock: (self: File, lockMode: ("shared" | "exclusive" | "none")?) -> boolean,
    --- Release any lock held on the file.
    --- @throws IO Error
    unlock: (self: File) -> (),
    --- Check whether this handle is connected to a terminal (TTY).
    --- @throws IO Error
    isTty: (self: File) -> boolean,
    --- Flush buffered file data and info to disk.
    --- Blocks the OS thread until complete and does not yield.
    --- @throws IO Error
    sync: (self: File) -> (),
    --- Map a region of the file into memory.
    --- @throws IO Error
    mmap: (self: File, opts: FileMemoryMapOptions?) -> FileMemoryMap
}

--- @class Descriptor
--- @summary An open directory handle used as the root for relative file system operations.
---
--- ```luau
--- local dir = zune.io.cwd()
--- local st = dir:statFile("zune.toml")
--- print(st.kind, st.size)
--- ```
type Dir = {
    --- Open a subdirectory at `path` relative to this directory.
    --- @throws IO Error
    openDir: (self: Dir, path: string | buffer, opts: OpenDirOptions?) -> Dir,
    --- Open a file at `path` relative to this directory.
    --- @throws IO Error
    openFile: (self: Dir, path: string | buffer, opts: OpenFileOptions?) -> File,
    --- Copy the file at `srcPath` to `destPath` inside `destDir`.
    --- @throws IO Error
    copyFile: (self: Dir, srcPath: string | buffer, destDir: Dir, destPath: string | buffer, opts: CopyFileOptions) -> (),
    --- Update the permission bits of the entry at `path`.
    --- @param mode Permission bits.
    --- @throws IO Error
    setFilePermissions: (self: Dir, path: string | buffer, mode: number, opts: FileResolveOptions?) -> (),
    --- Update the owner and group IDs of the entry at `path`.
    --- @param owner User ID.
    --- @param group Group ID.
    --- @throws IO Error
    setFileOwner: (self: Dir, path: string | buffer, owner: number, group: number, opts: FileResolveOptions?) -> (),
    --- Set the last-accessed and last-modified timestamps of `path`, in nanoseconds.
    --- @throws IO Error
    setFileTimestamps: (self: Dir, path: string | buffer, accessedTime: number, modifiedTime: number, opts: FileResolveOptions?) -> (),
    --- Get file info and nanosecond timestamps for the entry at `path`.
    --- @throws IO Error
    statFile: (self: Dir, path: string | buffer, opts: FileResolveOptions?) -> DescriptorStat,
    --- Create a symbolic link at `sym_link` pointing to `target`.
    --- @throws IO Error
    symLink: (self: Dir, target: string | buffer, sym_link: string | buffer, opts: CreateSymLinkOptions?) -> (),
    --- Create a hard link at `newPath` in `newDir` pointing to `oldPath`.
    --- @throws IO Error
    hardLink: (self: Dir, oldPath: string | buffer, newDir: Dir, newPath: string | buffer, opts: FileResolveOptions?) -> (),
    --- Write the target path of the symbolic link at `path` into `dest`.
    --- @return [bytes written] Number of bytes written, or `0` if `dest` is too small.
    --- @throws IO Error
    readLink: (self: Dir, path: string | buffer, dest: buffer, destOffset: number?, count: number?) -> number,
    --- Check whether `path` exists and has the requested permissions.
    access: (self: Dir, path: string | buffer, opts: DirAccessOptions?) -> boolean,
    --- Write the resolved absolute path of `path` into `dest`.
    --- @return [bytes written] Number of bytes written, or `0` if `dest` is too small.
    --- @throws IO Error
    realPathFile: (self: Dir, path: string | buffer, dest: buffer, destOffset: number?, count: number?) -> number,
    --- Create a single directory at `path`.
    --- @param mode Permission bits. Defaults to the platform's default directory mode.
    --- @throws [IO Error] Throws if `path` already exists or its parent directory is missing.
    createDir: (self: Dir, path: string | buffer, mode: number?) -> (),
    --- Create or open a file at `path` for writing.
    --- @throws IO Error
    createFile: (self: Dir, path: string | buffer, opts: CreateFileOptions?) -> File,
    --- Create a directory at `path`, including any missing parent directories.
    --- @throws IO Error
    createDirPath: (self: Dir, path: string | buffer) -> (),
    --- Move or rename `oldPath` to `newPath` in `newDir`, overwriting the destination if it exists.
    --- @throws IO Error
    rename: (self: Dir, oldPath: string | buffer, newDir: Dir, newPath: string | buffer) -> (),
    --- Move or rename `oldPath` to `newPath` in `newDir`, failing if the destination already exists.
    --- @throws [IO Error] Throws if the destination already exists.
    renamePreserve: (self: Dir, oldPath: string | buffer, newDir: Dir, newPath: string | buffer) -> (),
    --- Delete the file at `path`.
    --- @throws IO Error
    deleteFile: (self: Dir, path: string | buffer) -> (),
    --- Delete an empty directory at `path`.
    --- @throws [IO Error] Throws if the directory is not empty or does not exist.
    deleteDir: (self: Dir, path: string | buffer) -> (),
    --- Recursively delete the directory at `path` and all of its contents.
    --- @throws IO Error
    deleteTree: (self: Dir, path: string | buffer) -> (),
    --- Create an iterator over this directory's entries.
    --- @throws [IO Error] Throws if the directory was not opened with `iterate = true`.
    iterate: (self: Dir) -> DirIterator,
}

--- @class
--- @summary Watches registered file system paths and delivers change events.
---
--- ```luau
--- local watcher = zune.fs.createWatcher()
--- watcher:add("src", true)
--- local path, event = watcher:next()
--- print(path, event)
--- watcher:stop()
--- ```
type FileWatcher = {
    --- Register `path` with the watcher.
    --- @param recursive Watch subdirectories recursively when `true`.
    --- @default_param recursive false
    --- @throws IO Error
    add: (self: FileWatcher, path: string, recursive: boolean?) -> (),
    --- Stop watching `path`.
    --- @throws IO Error
    remove: (self: FileWatcher, path: string) -> (),
    --- Check the OS for pending watch events and add them to the queue.
    --- @throws IO Error
    drain: (self: FileWatcher) -> (),
    --- Get the next watch event from the queue, yielding if none are pending.
    --- @return [path] Changed file or directory path, or `nil` once stopped with `stop`.
    --- @return [event] Watch event kind, or `nil` once stopped with `stop`.
    --- @throws IO Error
    next: (self: FileWatcher) -> (string?, FileWatchEvent?),
    --- Stop the watcher and wake any thread waiting in `next`.
    stop: (self: FileWatcher) -> (),
}

type FileSystemLib = {
    --- Read an embedded asset bundled with the script, or read it relative to the calling file when running unbundled.
    --- In a bundled executable, only embedded files are loaded.
    --- @throws IO Error
    embedFile: (path: string) -> buffer,
    --- List the file paths embedded in the current bundle.
    --- @return [paths] Embedded file paths, or an empty table when running unbundled.
    --- @throws Memory Error
    embeddedFiles: () -> { string },
    --- List the script paths embedded in the current bundle.
    --- @return [paths] Embedded script paths, or an empty table when running unbundled.
    --- @throws Memory Error
    embeddedScripts: () -> { string },
    --- Create a unique directory in the system temporary folder and return a `Dir` handle to it.
    --- @throws IO Error
    createTempDir: (opts: CreateTempDirOptions?) -> Dir,
    --- Create a new `FileWatcher` for monitoring file and directory changes.
    --- @throws IO Error
    createWatcher: () -> FileWatcher,

    path: {
        --- Maximum path length accepted by the current platform, in bytes.
        max_path_bytes: number,

        --- Join path segments using the platform's path separator.
        --- @example
        --- - (`lib`, `main.luau`) -> `lib/main.luau`
        --- - (`lib`, `lib/main.luau`) -> `lib/lib/main.luau`
        --- @docs <Tabs items={['Unix', 'Windows']}>
        ---   <Tabs.Tab>
        ---   - (`lib`, `main.luau`) -> `lib/main.luau`
        ---   - (`lib`, `lib/main.luau`) -> `lib/lib/main.luau`
        ---   </Tabs.Tab>
        ---   <Tabs.Tab>
        ---   - (`lib`, `main.luau`) -> `lib\main.luau`
        ---   - (`lib`, `lib\main.luau`) -> `lib\lib\main.luau`
        ---   </Tabs.Tab>
        --- </Tabs>
        --- @return [path] Joined path, or `nil` when called with no arguments.
        join: (...string) -> string,
        --- Get the relative path from `from` to `to`.
        --- @example
        --- - (`lib`, `lib/main.luau`) -> `main.luau`
        --- - (`lib`, `main.luau`) -> `../main.luau`
        --- @docs <Tabs items={['Unix', 'Windows']}>
        ---   <Tabs.Tab>
        ---   - (`lib`, `lib/main.luau`) -> `main.luau`
        ---   - (`lib`, `main.luau`) -> `../main.luau`
        ---   </Tabs.Tab>
        ---   <Tabs.Tab>
        ---   - (`lib`, `lib/main.luau`) -> `main.luau`
        ---   - (`lib`, `main.luau`) -> `..\main.luau`
        ---   </Tabs.Tab>
        --- </Tabs>
        relative: (from: string, to: string) -> string,
        --- Join path segments and normalize `.` and `..` segments.
        --- @example
        --- - (`lib`, `main.luau`) -> `lib/main.luau`
        --- - (`lib`, `../main.luau`) -> `main.luau`
        --- @docs <Tabs items={['Unix', 'Windows']}>
        ---   <Tabs.Tab>
        ---   - (`lib`, `main.luau`) -> `lib/main.luau`
        ---   - (`lib`, `../main.luau`) -> `main.luau`
        ---   </Tabs.Tab>
        ---   <Tabs.Tab>
        ---   - (`lib`, `main.luau`) -> `lib\main.luau`
        ---   - (`lib`, `../main.luau`) -> `main.luau`
        ---   </Tabs.Tab>
        --- </Tabs>
        --- @return [path] Normalized path, or `nil` when called with no arguments.
        resolve: (...string) -> string,
        --- Get the parent directory of `path`.
        --- @example
        --- - `lib/main.luau` -> `lib`
        --- - `lib` -> `nil`
        --- @return [directory] Parent directory path, or `nil` if `path` has no directory part.
        dirname: (path: string) -> string?,
        --- Get the last part of `path`, including its file extension.
        --- @example
        --- - `/lib/main.test.luau` -> `main.test.luau`
        --- - `/lib/main.luau` -> `main.luau`
        basename: (path: string) -> string,
        --- Get the last part of `path` without its file extension.
        --- @example
        --- - `/lib/main.test.luau` -> `main.test`
        --- - `/lib/main.luau` -> `main`
        stem: (path: string) -> string,
        --- Get the file extension of `path`, including the leading dot.
        --- @example
        --- - `/lib/main.test.luau` -> `.luau`
        --- - `/lib/main.luau` -> `.luau`
        --- - `/lib/main.` -> `.`
        --- - `/lib/main` -> ``
        --- @return [extension] Extension with leading dot, or `""` if none is present.
        extension: (path: string) -> string,
        --- Check whether `path` is an absolute path for the current platform.
        isAbsolute: (path: string) -> boolean,
        --- Check whether `path` matches the glob `pattern`.
        globMatch: (path: string, pattern: string) -> boolean,
        --- Split `path` into an array of path segments.
        --- @return [segments] Array of path segments. On Windows, `disk` is set to the drive letter when present.
        parse: (path: string) -> { disk: string?, [number]: string }
    },
}

return {} :: FileSystemLib;
