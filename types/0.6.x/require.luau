--- @name Require
--- @global `zune.require`
--- @summary Resolve module paths and inspect zune's require cache.

type __0__ = typeof(nil);

export type RequireLib = {
    --- Resolve a module path following zune's `require` rules.
    --- @param path Module path starting with `@`, `./`, or `../`.
    --- @param from Base path to resolve from. Defaults to the calling file.
    --- @param config Pass `0` to ignore aliases, or a config table shaped like `{ luau = { aliases = ... } }`.
    --- @return [resolved path] Resolved file path.
    --- @throws Require Error
    navigate: (path: string | buffer, from: (string | buffer)?, config: (number | any)?) -> string,
    --- Get the cached module value for `resolvedPath`.
    --- @return [value] Cached module return value, or `nil` if it has not been required yet.
    getCached: (resolvedPath: string) -> any?,
}

return {} :: RequireLib;
