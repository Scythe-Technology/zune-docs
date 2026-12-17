--- @name Regular Expression
--- @global `zune.regex`
--- @summary Regular expression matching, searching, and replacement powered by [PCRE2](https://pcre2project.github.io/pcre2/).

type __0__ = typeof(nil);

export type RegexMatch = {
    string: string,
    --- 1-based starting character index in the input.
    index: number,
    name: string?,
}

--- @class
--- @summary A compiled PCRE2 regular expression pattern.
---
--- ```luau
--- local re = zune.regex.create("(\\w+)=(\\d+)")
--- local m = re:search("port=8080")
--- if m then
---     print(m[2].string, m[3].string) -- "port", "8080"
--- end
--- ```
type Regex = {
    --- Match the pattern against the entire `input`.
    --- @return [matches] Full match and capture groups, or `nil` if `input` does not match.
    match: (self: Regex, input: string | buffer) -> {RegexMatch}?,
    --- Search anywhere in `input` for the first match.
    --- @return [matches] First match and its capture groups, or `nil` if not found.
    search: (self: Regex, input: string | buffer) -> {RegexMatch}?,
    --- Collect captured matches from `input`, where each entry begins with the full match followed by its capture groups.
    --- @param global Collect all matches when `true`, or only the first match when `false`.
    --- @default_param global false
    --- @return [matches] List of match groups.
    captures: (self: Regex, input: string | buffer, global: boolean?) -> {{RegexMatch}},
    --- Split `input` around matches of the pattern.
    --- @param global Split on all matches when `true`, or only the first match when `false`.
    --- @default_param global false
    --- @return [parts] Split strings.
    split: (self: Regex, input: string | buffer, global: boolean?) -> {string},
    --- Check whether the entire `input` matches the pattern.
    isMatch: (self: Regex, input: string | buffer) -> boolean,
    --- Format the first match in `str` using the template `format`.
    --- @param format Template string where `$0` is the full match and `$1`, `$2`, ... are capture groups.
    --- @throws Regex Error
    format: (self: Regex, str: string, format: string) -> string,
    --- Replace the first match in `str` with `replacement`.
    --- @param replacement Replacement string where `$0` is the full match and `$1`, `$2`, ... are capture groups.
    --- @throws Regex Error
    replace: (self: Regex, str: string, replacement: string) -> string,
    --- Replace all matches in `str` with `replacement`.
    --- @param replacement Replacement string where `$0` is the full match and `$1`, `$2`, ... are capture groups.
    --- @throws Regex Error
    replaceAll: (self: Regex, str: string, replacement: string) -> string,
}

type RegexLib = {
    --- Compile a PCRE2 regular expression pattern.
    ---
    --- Supported flags:
    --- - `i` — Case-insensitive matching.
    --- - `m` — Multiline mode (`^` and `$` match line boundaries).
    --- - `u` — UTF-8 mode.
    --- @throws [Regex Error] Throws if the pattern is invalid or `flags` contains unknown flags.
    create: (pattern: string | buffer, flags: string?) -> Regex,
}

return {} :: RegexLib;
