--- @name Format
--- @global `zune.fmt`
--- @summary Format values with zune's pretty-printer and configure its output settings.

type __0__ = typeof(nil);

type FmtLib = {
    --- Format one or more values the same way `print` does.
    --- Still produces formatted output even when formatted `print` is disabled.
    --- @return [formatted] Formatted string, or `""` when called with no arguments.
    --- @throws Memory Error
    format: (...any) -> string,
    --- Check whether formatted output will use ANSI colors.
    --- @return [enabled] `true` when color output is enabled and `NO_COLOR` is unset or `"0"`.
    useColors: () -> boolean,
    --- Enable or disable pretty formatting for `print`.
    --- Does not affect `fmt.format`.
    setEnabled: (enabled: boolean) -> (),
    --- Set the indentation style used when formatting tables.
    ---
    --- Styles:
    --- - `0` — Two spaces.
    --- - `1` — Four spaces (default).
    --- - `2` — Tabs.
    --- @param indent Indentation style (`0` to `255`).
    setIndent: (indent: number) -> (),
    --- Set the maximum nesting depth when formatting tables.
    --- Defaults to `4`.
    --- @param depth Maximum depth (`0` to `255`).
    setMaxDepth: (depth: number) -> (),
    --- Enable or disable ANSI colors in formatted output.
    setUseColor: (enabled: boolean) -> (),
    --- Toggle whether table memory addresses are included in formatted output.
    setTableAddress: (enabled: boolean) -> (),
    --- Toggle whether cyclic tables expand up to `max_depth` instead of stopping at the cycle.
    setRecursiveTable: (enabled: boolean) -> (),
    --- Toggle whether table keys are printed in sorted order.
    setSorted: (enabled: boolean) -> (),
    --- Set the maximum number of buffer bytes shown in formatted output.
    --- Defaults to `48`.
    --- @param max Maximum bytes to show (`0` to `32767`). Set to `0` to show only the buffer address.
    setBufferMaxDisplay: (max: number) -> (),
}

return {} :: FmtLib;
