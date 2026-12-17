--- @name C
--- @global `zune.c`
--- @summary Foreign function interface (FFI) for calling external C functions, loading shared libraries, and working with raw memory and C types.

type __0__ = typeof(nil);

--- @class
--- @summary A dynamically loaded shared library handle.
---
--- ```luau
--- local c = zune.c
--- local lib = c.dlopen(`./{c.prefix}sample.{c.suffix}`)
--- local sym = lib:getSymbol("add")
--- ```
export type DynamicLibrary = {
    --- Look up an exported symbol by name.
    --- @return [pointer] Pointer to the symbol, or `nil` if not found.
    getSymbol: (self: DynamicLibrary, symbol: string) -> CPointer?,
}

--- @class
--- @summary Describes the size, alignment, and ABI layout of a C data type.
---
--- ```luau
--- local i32 = zune.c.types.int32
--- print(i32:size(), i32:alignment()) -- 4, 4
--- local arr = i32:array(4)
--- ```
type CType = {
    --- Get the size of this type in bytes.
    size: (self: CType) -> number,
    --- Get the byte alignment of this type.
    alignment: (self: CType) -> number,
    --- Create a fixed-length C array type of `count` elements.
    --- @param count Number of elements (`1` to `2147483647`).
    --- @throws Memory Error
    array: (self: CType, count: number) -> CArrayType,
}

--- @class CType
--- @summary A packed 32-bit float (`f32`) vector type.
---
--- ```luau
--- local vec3 = zune.c.types.vector3_32
--- print(vec3:size(), vec3:offset(1)) -- 12, 4
--- ```
type CVectorType = {
    --- Get the byte offset of the element at 0-based `index`.
    --- @throws [Memory Error] Throws if `index` is out of bounds.
    offset: (self: CVectorType, index: number) -> number,
}

--- @class CType
--- @summary A C struct layout type built with `c.struct`.
---
--- ```luau
--- local Point = zune.c.struct {
---     { x = zune.c.types.float },
---     { y = zune.c.types.float },
--- }
--- local buf = Point:new({ x = 1, y = 2 })
--- print(Point:offset("y")) -- 4
--- ```
type CStructureType = {
    --- Get the byte offset of `field` within the struct.
    --- @throws [Memory Error] Throws if `field` does not exist in this struct.
    offset: (self: CStructureType, field: string) -> number,
    --- Allocate a buffer for this struct and fill it with the given fields.
    --- @param fields Table of field values. Omitted fields default to zero.
    --- @throws Memory Error
    new: (self: CStructureType, fields: { [string]: buffer | number | CPointer | vector }) -> buffer,
}

--- @class CType
--- @summary A fixed-length C array layout type.
---
--- ```luau
--- local ints = zune.c.types.int32:array(3)
--- local buf = ints:new({ 10, 20, 30 })
--- print(buffer.readi32(buf, ints:offset(2))) -- 30
--- ```
type CArrayType = {
    --- Get the byte offset of the element at 0-based `index`.
    --- @throws [Memory Error] Throws if `index` is out of bounds.
    offset: (self: CArrayType, index: number) -> number,
    --- Allocate a buffer sized for this array and fill it from 1-based entries in `values`.
    --- @param values 1-based array of element values. Omitted slots default to zero.
    --- @throws Memory Error
    new: (self: CArrayType, values: { [number]: buffer | number | CPointer | vector }) -> buffer,
}

--- @class CType
--- @summary A C pointer type that can optionally carry a runtime type tag.
---
--- ```luau
--- local Handle = zune.c.types.pointer:newTag("Handle")
--- local ptr = zune.c.create(Handle)
--- print(Handle:tag(), zune.c.tagName(ptr:tag()))
--- zune.c.free(ptr)
--- ```
type CPointerType = {
    --- Get the numeric tag ID of this pointer type (`0` means untagged).
    tag: (self: CPointerType) -> number,
    --- Register a new pointer type tagged with `tag`.
    --- @throws [Memory Error] Throws if this pointer type is already tagged.
    newTag: (self: CPointerType, tag: string | buffer) -> CPointerType,
}

export type AnyCType = CType | CStructureType | CArrayType | CPointerType | CVectorType

--- @class
--- @summary A raw C memory address with bounds-aware read, write, and lifetime controls.
---
--- ```luau
--- local ptr = zune.c.alloc(4, 4)
--- ptr:writei32(0, 42)
--- print(ptr:readi32(0)) -- 42
--- zune.c.free(ptr)
--- ```
type CPointer = {
    --- Allow the garbage collector to free this allocated pointer once unreachable.
    release: (self: CPointer) -> CPointer,
    --- Prevent the garbage collector from freeing this allocated pointer.
    retain: (self: CPointer) -> CPointer,
    --- Get the pointer's tag ID, or set its tag ID and return the pointer.
    tag: 
        & ((self: CPointer) -> number)
        & ((self: CPointer, tag: number) -> CPointer),
    --- Take an allocated pointer out of GC management so you can free it manually with `c.free`.
    --- @return [pointer] Unmanaged pointer, or `nil` for a null pointer.
    --- @throws [Memory Error] Throws on any non-null static pointer.
    drop: (self: CPointer) -> CPointer?,
    --- Create a new pointer offset by `offset` bytes from this address.
    --- @throws [Memory Error] Throws on a negative offset from null or if the offset exceeds a known size.
    offset: (self: CPointer, offset: number) -> CPointer,
    --- Get the raw pointer address as a `usize`-sized buffer.
    address: (self: CPointer) -> buffer,
    --- Copy `count` bytes from this pointer at `srcOffset` into `dest` at `destOffset`, and return `dest`.
    read: (self: CPointer, srcOffset: number, dest: buffer | CPointer, destOffset: number, count: number) -> buffer,
    --- Copy `count` bytes from `src` at `srcOffset` into this pointer at `destOffset`.
    --- @return [bytes written] Number of bytes written, or `0` if the write is out of bounds.
    --- @return [error] Error message if out of bounds, or `nil` on success.
    --- @throws [Memory Error] Throws if the pointer references a freed or invalid address.
    write: (self: CPointer, destOffset: number, src: buffer | CPointer, srcOffset: number, count: number) -> (number, string?),
    --- Read a signed 8-bit integer at `offset`.
    --- @default_param offset 0
    readi8: (self: CPointer, offset: number?) -> number,
    --- Read a signed 16-bit integer at `offset`.
    --- @default_param offset 0
    readi16: (self: CPointer, offset: number?) -> number,
    --- Read a signed 32-bit integer at `offset`.
    --- @default_param offset 0
    readi32: (self: CPointer, offset: number?) -> number,
    --- Read a signed 64-bit integer at `offset` as an 8-byte buffer (since Luau numbers cannot fit all 64-bit integers).
    --- @default_param offset 0
    readi64: (self: CPointer, offset: number?) -> buffer,
    --- Read an unsigned 8-bit integer at `offset`.
    --- @default_param offset 0
    readu8: (self: CPointer, offset: number?) -> number,
    --- Read an unsigned 16-bit integer at `offset`.
    --- @default_param offset 0
    readu16: (self: CPointer, offset: number?) -> number,
    --- Read an unsigned 32-bit integer at `offset`.
    --- @default_param offset 0
    readu32: (self: CPointer, offset: number?) -> number,
    --- Read an unsigned 64-bit integer at `offset` as an 8-byte buffer (since Luau numbers cannot fit all 64-bit integers).
    --- @default_param offset 0
    readu64: (self: CPointer, offset: number?) -> buffer,
    --- Read a 32-bit float at `offset`.
    --- @default_param offset 0
    readf32: (self: CPointer, offset: number?) -> number,
    --- Read a 64-bit float at `offset`.
    --- @default_param offset 0
    readf64: (self: CPointer, offset: number?) -> number,
    --- Read a pointer address at `offset`.
    --- @default_param offset 0
    readptr: (self: CPointer, offset: number?) -> CPointer,
    --- Write a signed 8-bit integer at `offset`. Booleans write `1` or `0`.
    writei8: (self: CPointer, offset: number, value: number | buffer | boolean) -> (),
    --- Write a signed 16-bit integer at `offset`. Booleans write `1` or `0`.
    writei16: (self: CPointer, offset: number, value: number | buffer | boolean) -> (),
    --- Write a signed 32-bit integer at `offset`. Booleans write `1` or `0`.
    writei32: (self: CPointer, offset: number, value: number | buffer | boolean) -> (),
    --- Write a signed 64-bit integer at `offset`.
    --- @param value Integer, boolean (`1` or `0`), or buffer of at least 8 bytes.
    writei64: (self: CPointer, offset: number, value: number | buffer | boolean) -> (),
    --- Write an unsigned 8-bit integer at `offset`. Booleans write `1` or `0`.
    writeu8: (self: CPointer, offset: number, value: number | buffer | boolean) -> (),
    --- Write an unsigned 16-bit integer at `offset`. Booleans write `1` or `0`.
    writeu16: (self: CPointer, offset: number, value: number | buffer | boolean) -> (),
    --- Write an unsigned 32-bit integer at `offset`. Booleans write `1` or `0`.
    writeu32: (self: CPointer, offset: number, value: number | buffer | boolean) -> (),
    --- Write an unsigned 64-bit integer at `offset`.
    --- @param value Integer, boolean (`1` or `0`), or buffer of at least 8 bytes.
    writeu64: (self: CPointer, offset: number, value: number | buffer | boolean) -> (),
    --- Write a 32-bit float at `offset`. Booleans write `1` or `0`.
    writef32: (self: CPointer, offset: number, value: number | buffer | boolean) -> (),
    --- Write a 64-bit float at `offset`. Booleans write `1` or `0`.
    writef64: (self: CPointer, offset: number, value: number | buffer | boolean) -> (),
    --- Write a pointer address at `offset`.
    writeptr: (self: CPointer, offset: number, value: CPointer) -> (),
    --- Get the pointer's known size in bytes (or `nil` if unknown), or set the size on a static pointer.
    size:
        & ((self: CPointer) -> number?)
        & ((self: CPointer, size: number) -> ()),
    --- Get the pointer's known alignment in bytes (or `nil` if unknown), or set it once to a power of two on a static pointer.
    alignment:
        & ((self: CPointer) -> number?)
        & ((self: CPointer, alignment: number) -> ()),
    --- Read bytes from `offset` through the next null (`0`) terminator byte (inclusive) into a buffer.
    --- @default_param offset 0
    --- @return [bytes] Buffer containing bytes through the null terminator, or a 1-byte zero buffer if no null byte is found within a known size.
    span: (self: CPointer, offset: number?) -> buffer,
}

type CLib = {
    --- Platform-specific shared library filename prefix:
    --- - Windows: `""` (none)
    --- - Linux: `"lib"`
    --- - macOS: `"lib"`
    prefix: string,
    --- Platform-specific shared library filename suffix:
    --- - Windows: `"dll"`
    --- - Linux: `"so"`
    --- - macOS: `"dylib"`
    suffix: string,
    --- Built-in C primitive and vector types for use with `struct`, `fn`, `closure`, and `create`.
    types: {
        void: CType,
        bool: CType,
        int8: CType,
        uint8: CType,
        int16: CType,
        uint16: CType,
        int32: CType,
        uint32: CType,
        int64: CType,
        uint64: CType,
        usize: CType,
        isize: CType,
        c_int: CType,
        c_uint: CType,
        c_long: CType,
        c_ulong: CType,
        float: CType,
        double: CType,
        pointer: CPointerType,
        vector2_32: CVectorType,
        vector3_32: CVectorType,
    },
    --- Create a null `CPointer`.
    null: () -> CPointer,
    --- Allocate a pointer-sized slot and store the address of `src` in it (creating a pointer to `src`).
    --- @throws Memory Error
    ptr: (src: CPointer) -> CPointer,
    --- Create a `CPointer` from a raw `usize` address stored at the start of `src`.
    --- @param src Buffer whose first `usize` bytes hold the raw address.
    --- @throws [Memory Error] Throws if `src` is shorter than `usize`.
    ptrFromAddress: (src: buffer) -> CPointer,
    --- Get a `CPointer` to the active `lua_State`.
    --- @param mainthread Return the main state instead of the current thread when `true`.
    --- @default_param mainthread false
    --- @throws Memory Error
    getLuaState: (mainthread: boolean?) -> CPointer,
    --- Get a cached static `CPointer` to the runtime's read-only `LuauApi` C-ABI function table.
    --- Repeated calls return the same `CPointer` instance (`c.getLuaApi() == c.getLuaApi()`).
    --- @throws Memory Error
    getLuaApi: () -> CPointer,
    --- Call a native C module loader function with the current `lua_State` and `LuauApi` table.
    --- @param srcPtr Static/symbol `CPointer` (for example from `DynamicLibrary:getSymbol`) pointing to a C function with signature `int (*)(lua_State* L, const LuauApi* api)`.
    --- @param ...any Optional extra arguments forwarded to the loader starting at stack index `1`.
    --- @return [values] Top values pushed onto the Luau stack by the loader.
    --- @throws [Memory Error] Throws if `srcPtr` is not a valid callable static pointer or points to a null or freed address.
    --- @throws [Luau Error] Throws if the stack overflows, the loader returns a negative value or invalid return count, or the loader raises a Luau error.
    loadLuaModule: (srcPtr: CPointer, ...any) -> ...any,
    --- Allocate `size` zero-filled bytes with the given byte `alignment`.
    --- @param alignment Byte alignment (power of two, greater than `0`).
    --- @default_param alignment 1
    --- @throws [Memory Error] Throws if `alignment` is `0` or not a power of two.
    alloc: (size: number, alignment: number?) -> CPointer,
    --- Allocate zero-filled memory matching the size and alignment of `type`.
    --- If `type` is a tagged pointer type, copies its tag onto the returned pointer.
    --- @throws Memory Error
    create: (type: AnyCType) -> CPointer,
    --- Free memory allocated by `alloc`, `create`, or `dupe`.
    --- Static pointers can only be freed if their size has been set.
    --- @throws [Memory Error] Throws if the pointer has already been freed or cannot be freed.
    free: (src: CPointer) -> (),
    --- Copy the contents of `src` into a new heap allocation and return a `CPointer` to it.
    --- @throws [Memory Error] Throws if `src` is a pointer without a live address or known size.
    dupe: (src: buffer | CPointer | vector) -> CPointer,
    --- Get the registered name for pointer tag ID `tag`.
    --- @return [name] Registered tag name, or `nil` if `tag` is `0` or unknown.
    tagName: (tag: number) -> string?,
    --- Build a C struct type from an ordered array of single-entry `{ name = type }` field tables.
    --- @example
    --- ```luau
    --- c.struct {
    ---     { age = c.types.uint8 },
    ---     { height = c.types.float },
    --- }
    --- ```
    --- @param alignment Minimum struct alignment in bytes (must be a power of two).
    --- @throws [Memory Error] Throws if two fields share the same name.
    --- @throws [Memory Error] Throws if `alignment` is `0`, not a power of two, or smaller than any field's alignment.
    struct: (fields: {{ [string]: AnyCType }}, alignment: number?) -> CStructureType,
    --- Wrap a static C function pointer as a callable Luau function with the given signature.
    --- @throws [Memory Error] Throws if `srcPtr` is an allocated (non-static) pointer.
    --- @throws [Memory Error] Throws if `args` contains `c.types.void`.
    fn: (returns: AnyCType, args: { AnyCType }, srcPtr: CPointer) -> ((...any) -> any),
    --- Create a C function pointer that calls the Luau function `handler`.
    --- The returned closure can only be called from the main thread.
    --- @throws Memory Error
    closure: (returns: AnyCType, args: { AnyCType }, handler: (...any) -> any) -> CPointer,
    --- Load a shared library from `path`.
    --- @throws [IO Error] Throws if the library is missing or fails to load.
    dlopen: (path: string) -> DynamicLibrary,
}

return {} :: CLib;
