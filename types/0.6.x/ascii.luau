--- @name ASCII Manipulation
--- @global `zune.ascii`
--- @summary Case-insensitive ASCII comparisons, searching, and single-byte checks or conversions.

type __0__ = typeof(nil);
type CPointer = typeof(nil :: any);

type MemWritableSlice = typeof(nil :: any);
type MemReadableSlice = typeof(nil :: any);

type AsciiLib = {
    --- Check whether `a` and `b` have the same length and identical bytes, ignoring ASCII case.
    --- @example
    --- - (`"AbC"`, `"abc"`) -> `true`
    --- - (`"Ab"`, `"abc"`) -> `false`
    eqlIgnoreCase: (a: MemReadableSlice, b: MemReadableSlice) -> boolean,
    --- Compare a byte range in `a` with a byte range in `b`, ignoring ASCII case.
    --- @param aOffset 0-based starting byte offset in `a`.
    --- @param bOffset 0-based starting byte offset in `b`.
    --- @param count Number of bytes to compare. Compares through the end of each slice when omitted.
    eqlIgnoreCaseSlice: (a: MemReadableSlice, aOffset: number, b: MemReadableSlice, bOffset: number, count: number?) -> boolean,
    --- Check whether `slice` starts with `needle`, ignoring ASCII case.
    --- @example
    --- - (`"boB"`, `"Bo"`) -> `true`
    --- - (`"Needle"`, `"haystack"`) -> `false`
    startsWithIgnoreCase: (slice: MemReadableSlice, needle: MemReadableSlice) -> boolean,
    --- Check whether `slice` ends with `needle`, ignoring ASCII case.
    --- @example
    --- - (`"HaYsTaCk"`, `"stack"`) -> `true`
    --- - (`"BoB"`, `"Bo"`) -> `false`
    endsWithIgnoreCase: (slice: MemReadableSlice, needle: MemReadableSlice) -> boolean,
    --- Find the first occurrence of `needle` in `slice`, ignoring ASCII case.
    --- @example
    --- - (`"one Two Three Four"`, `"foUr"`) -> `14`
    --- @return [index] 0-based byte index of the first match, or `nil` if not found.
    findIgnoreCase: (slice: MemReadableSlice, needle: MemReadableSlice) -> number?,
    --- Search `slice` starting at `offset` for `needle`, ignoring ASCII case.
    --- @param offset 0-based starting byte offset.
    --- @param count Maximum bytes to search. Searches through the end of `slice` when omitted.
    --- @return [index] 0-based byte index from the start of `slice`, or `nil` if not found.
    findIgnoreCasePos: (slice: MemReadableSlice, offset: number, needle: MemReadableSlice, count: number?) -> number?,
    --- Check whether `a` comes before `b` in ASCII byte order, ignoring case.
    --- A shorter matching prefix comes first.
    --- @example
    --- - (`"ab"`, `"abc"`) -> `true`
    --- - (`"abc"`, `"ABC"`) -> `false`
    lessThanIgnoreCase: (a: MemReadableSlice, b: MemReadableSlice) -> boolean,
    --- Check whether the byte range in `a` comes before the byte range in `b` in ASCII byte order, ignoring case.
    --- @param aOffset 0-based starting byte offset in `a`.
    --- @param bOffset 0-based starting byte offset in `b`.
    --- @param count Number of bytes to compare. Compares through the end of each slice when omitted.
    lessThanIgnoreCaseSlice: (a: MemReadableSlice, aOffset: number, b: MemReadableSlice, bOffset: number, count: number?) -> boolean,
    --- Check whether byte `c` is an ASCII letter or digit (`A`-`Z`, `a`-`z`, or `0`-`9`).
    isAlphanumeric: (c: number) -> boolean,
    --- Check whether byte `c` is an ASCII letter (`A`-`Z` or `a`-`z`).
    isAlphabetic: (c: number) -> boolean,
    --- Check whether byte `c` is an ASCII control character (`0x00`-`0x1F` or `0x7F`).
    isControl: (c: number) -> boolean,
    --- Check whether byte `c` is an ASCII decimal digit (`0`-`9`).
    isDigit: (c: number) -> boolean,
    --- Check whether byte `c` is ASCII whitespace (space, `\t`, `\n`, `\v`, `\f`, or `\r`).
    isWhitespace: (c: number) -> boolean,
    --- Check whether byte `c` is a lowercase ASCII letter (`a`-`z`).
    isLower: (c: number) -> boolean,
    --- Check whether byte `c` is an uppercase ASCII letter (`A`-`Z`).
    isUpper: (c: number) -> boolean,
    --- Check whether byte `c` is an ASCII hexadecimal digit (`0`-`9`, `A`-`F`, or `a`-`f`).
    isHex: (c: number) -> boolean,
    --- Check whether byte `c` is a 7-bit ASCII value (`0`-`127`).
    isAscii: (c: number) -> boolean,
    --- Convert a lowercase ASCII letter byte (`a`-`z`) to uppercase (`A`-`Z`).
    --- @example
    --- - `string.byte("a")` (97) -> `string.byte("A")` (65)
    --- - `string.byte("?")` (63) -> `string.byte("?")` (63)
    --- @return [byte] Uppercase byte if `c` is `a`-`z`, or `c` unchanged otherwise.
    toUpper: (c: number) -> number,
    --- Convert an uppercase ASCII letter byte (`A`-`Z`) to lowercase (`a`-`z`).
    --- @example
    --- - `string.byte("A")` (65) -> `string.byte("a")` (97)
    --- - `string.byte("?")` (63) -> `string.byte("?")` (63)
    --- @return [byte] Lowercase byte if `c` is `A`-`Z`, or `c` unchanged otherwise.
    toLower: (c: number) -> number,
}

return {} :: AsciiLib;
