--- @name Debug
--- @global `zune.debug`
--- @summary Access zune's verbose debugging utilities.

type __0__ = typeof(nil);

type DebugLib = {
    --- Format the call stack starting at `level` as a single string.
    --- @param level Starting stack frame level (0-based).
    --- @param limit Maximum number of frames to include.
    --- @return [trace] Formatted stack trace string, or `""` when `limit` is `0`.
    --- @throws [Luau Error] Throws if `level` is negative.
    dumpStacktrace: (level: number, limit: number?) -> string,
    --- Get the source file path of the stack frame at `level`.
    --- @param level Stack frame level to inspect.
    --- @default_param level 1
    --- @return [path] Source file path, or `nil` if the frame has no `@` file source.
    --- @throws [Luau Error] Throws if `level` is negative.
    source: (level: number?) -> string?,
}

return {} :: DebugLib;
