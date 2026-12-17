--- @name Luau
--- @global `zune.luau`
--- @summary Parse, compile, load, and inspect Luau code.

type __0__ = typeof(nil);

export type LuauCompileOptions = {
    --- Debug info level (`0` to `2`). Defaults to the runtime setting.
    debug_level: number?,
    --- Optimization level (`0` to `2`). Defaults to the runtime setting.
    optimization_level: number?,
    --- Code coverage level (`0` to `2`).
    coverage_level: number?,
    --- Type info level (`0` to `1`).
    type_info_Level: number?,
}

export type LuauLoadOptions = {
    --- Custom global environment table for the loaded chunk.
    --- Providing a table with a metatable disables native codegen.
    env: {[any]: any}?,
    --- Chunk name shown in stack traces and debug info.
    --- @default "(load)"
    chunk_name: string?,
    --- Compile the loaded chunk with native codegen when `true`, as long as native codegen is supported and JIT is enabled.
    --- @default false
    native_code_gen: boolean?,
}

export type LuauCoverageData = {
    name: string,
    line: number,
    depth: number,
    [number]: number,
};

type Position = {
    line: number,
    column: number,
}

export type Location = {
    begin: Position,
    ["end"]: Position,
}

export type ParseResult = {
    --- Syntax errors found while parsing. `span_start` and `span_stop` are vectors of `(column, line, 0)`.
    errors: {
        {
            message: string,
            span_start: vector,
            span_stop: vector,
        }
    }?,
    root: {any},
    eof: { text: "", position: Position, tag: "eof" },
    lines: number,
    line_offsets: {number},
    hotcomments: {
        {
            header: boolean,
            content: string,
            span_start: vector,
            span_stop: vector,
        }
    },
}

export type LuauFFlagBoolean = {
    name: string,
    type: "boolean",
    value: boolean,
    dynamic: boolean,
}

export type LuauFFlagInteger = {
    name: string,
    type: "integer",
    value: number,
    dynamic: boolean,
}

export type LuauFFlag = LuauFFlagBoolean | LuauFFlagInteger

type LuauLib = {
    --- Compile Luau source code into bytecode.
    --- @throws [Luau Error] Throws the compiler error message if compilation fails or an option is out of range.
    compile: (source: string | buffer, opts: LuauCompileOptions?) -> buffer,
    --- Load compiled Luau bytecode into a callable function.
    --- @throws [Luau Error] Throws if the bytecode is invalid.
    load: (bytecode: string | buffer, opts: LuauLoadOptions?) -> ((...any) -> ...any),
    --- Get line hit counts collected while `fn` ran.
    coverage: (fn: (...any) -> ...any) -> { LuauCoverageData },
    --- Call a function on the current thread without allowing it to yield, and return its results.
    sync: <R..., A...>((A...) -> R..., A...) -> R...,
    --- Run the Luau garbage collector.
    --- @param step Pass `true` to run a single step instead of a full collection cycle.
    garbagecollect: (step: boolean?) -> (),
    fflag: {
        --- Get the current value and info of a Luau fast flag.
        --- @throws [Luau Error] Throws if no fast flag exists with `name`.
        get: (name: string) -> LuauFFlag,
        --- Set the value of a Luau fast flag.
        --- @throws [Luau Error] Throws if no fast flag exists with `name` or `value` has the wrong type.
        set: (name: string, value: boolean | number) -> (),
        --- List all Luau fast flags and their current values.
        list: () -> { LuauFFlag }
    },
    --- Parse Luau source code into an AST.
    --- @return [result] Parsed AST table. On syntax errors, `errors` holds the errors and `root` is empty.
    parse: (src: string | buffer) -> ParseResult,
    --- Parse a single Luau expression into an AST node.
    --- @return [result] Parsed expression AST node, or a result table with `errors` set on syntax errors.
    parseExpr: (src: string | buffer) -> any,
}

return {} :: LuauLib;
