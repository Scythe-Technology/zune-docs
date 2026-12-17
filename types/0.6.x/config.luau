--- @name Config
--- @global `zune.config`
--- @summary Read and load zune runtime config settings.

type __0__ = typeof(nil);
type Dir = typeof(nil :: any);

export type ZuneConfiguration = {
    runtime: {
        use_detailed_error: boolean,
        luau: {
            default_ncg: boolean,
            jit_enabled: boolean,
            debug_level: number,
            optimization_level: number,
            coverage_level: number,
        },
        features: {
            io: boolean,
            mem: boolean,
            fmt: boolean,
            luau: boolean,
            task: boolean,
            debug: boolean,
            ascii: boolean,
            serde: boolean,
            regex: boolean,
            config: boolean,
            crypto: boolean,
            random: boolean,
            require: boolean,
            testing: boolean,
            process: boolean,
            platform: boolean,
            fs: boolean,
            c: boolean,
            gpio: boolean,
            hash: boolean,
            net: boolean,
            time: boolean,
            thread: boolean,
        },
    },
    format: {
        enabled: boolean,
        indent: number,
        max_depth: number,
        use_color: boolean,
        table_address: boolean,
        recursive_table: boolean,
        sorted: boolean,
        buffer_max_display: number,
    },
    workspace: {
        run_path: string?,
        scripts: { [string]: string },
    }
}

type ConfigLib = {
    --- Get the active runtime config.
    --- @throws Memory Error
    get: () -> ZuneConfiguration,
    --- Read a TOML file from `dir` at `path` and apply it to the active runtime settings.
    --- Exits the process if a config field has the wrong type.
    ---
    --- (Command context only.)
    --- @throws [IO Error] Throws if the file cannot be read or contains invalid TOML.
    loadFromFile: (dir: Dir, path: string | buffer) -> (),
    --- Parse a TOML config string and apply it to the active runtime settings.
    --- Exits the process if a config field has the wrong type.
    ---
    --- (Command context only.)
    --- @throws [IO Error] Throws if the TOML input is invalid.
    loadFromToml: (toml: string | buffer) -> (),
    --- Read a TOML file into a new config table without changing the active runtime settings.
    --- Returns default settings if the file is missing, unreadable, or invalid TOML.
    --- Exits the process if a config field has the wrong type.
    --- Note that `workspace.cwd` and `runtime.luau.fflags` are still applied.
    ---
    --- (Command context only.)
    --- @throws Memory Error
    getFromFile: (dir: Dir, path: string | buffer) -> ZuneConfiguration,
    --- Parse a TOML config string into a new table without changing the active runtime settings.
    --- Returns default settings if the TOML input is invalid.
    --- Exits the process if a config field has the wrong type.
    --- Note that `workspace.cwd` and `runtime.luau.fflags` are still applied.
    ---
    --- (Command context only.)
    --- @throws Memory Error
    getFromToml: (toml: string | buffer) -> ZuneConfiguration,
}

return {} :: ConfigLib;
