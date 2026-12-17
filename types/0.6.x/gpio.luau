--- @name GPIO
--- @global `zune.gpio`
--- @summary Access General Purpose Input/Output (GPIO) chips and lines.
---
--- **Linux Only**

type __0__ = typeof(nil);

--- @class
--- @summary An open GPIO line handle for digital input or output.
---
--- ```luau
--- local line = zune.gpio.request({
---     chip = 0,
---     offset = 17,
---     direction = "out",
---     consumer = "app",
---     initial = false,
--- })
--- line:write(true)
--- line:close()
--- ```
type GPIOLine = {
    --- Read the current logic level of the line.
    --- @return [high] `true` for high, `false` for low.
    --- @throws [Platform Error] Throws if the line has been closed.
    read: (self: GPIOLine) -> boolean,
    --- Set the logic level of an output line.
    --- @throws [Platform Error] Throws if the line is closed or not configured for output.
    write: (self: GPIOLine, value: boolean) -> (),
    close: (self: GPIOLine) -> (),
}

export type GPIOChip = {
    name: string,
    label: string,
    lines: number,
}

export type GPIOLineInfo = {
    offset: number,
    name: string,
    consumer: string,
    used: boolean,
    direction: "in" | "out" | "unknown",
    active_low: boolean,
}

export type GPIORequestOptions = {
    chip: number | string,
    offset: number,
    direction: "in" | "out",
    --- Consumer label assigned to the line (`1` to `31` bytes).
    consumer: string,
    --- Initial output level. Only valid when `direction` is `"out"`.
    initial: boolean,
}

type GPIOLib = {
    --- Check whether at least one GPIO chip can be opened on this machine.
    --- @return [available] `true` if a GPIO chip can be opened, or `false` if none are available.
    --- @throws [Platform Error] Throws `UnsupportedPlatform` on non-Linux platforms.
    available: () -> boolean,
    --- List all GPIO chips that can be opened on this machine.
    --- @throws [Platform Error] Throws `gpio unsupported` if no GPIO chips can be accessed.
    chips: () -> { GPIOChip },
    --- Get info for a single GPIO chip by index or device name (such as `"gpiochip0"`).
    --- @throws Platform Error
    chip: (index: number | string) -> GPIOChip,
    --- Get info for a single GPIO line at `offset` on the given chip.
    --- @throws [Platform Error] Throws if `offset` is out of range for the chip.
    line: (index: number | string, offset: number) -> GPIOLineInfo,
    --- Request exclusive access to a GPIO line and return an open `GPIOLine` handle.
    --- @throws Platform Error
    request: (opts: GPIORequestOptions) -> GPIOLine,
}

return {} :: GPIOLib;
