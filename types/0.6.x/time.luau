--- @name Time
--- @global `zune.time`
--- @summary Work with wall-clock timestamps, calendar dates, monotonic instants, and CPU clocks.

type __0__ = typeof(nil);

export type TimeDictionary = {
    year: number,
    month: number,
    day: number,
    hour: number,
    minute: number,
    second: number,
    millisecond: number,
}

--- @class
--- @summary A point in time with calendar formatting and conversion methods.
---
--- ```luau
--- local now = zune.time.date.now()
--- print(now:toIsoDate())
--- print(now:formatUniversalTime("%Y-%m-%d"))
--- ```
type DateTime = {
    --- Unix timestamp in whole seconds.
    timestamp: number,
    --- Unix timestamp in milliseconds.
    timestamp_millis: number,
    --- Convert this timestamp to calendar fields in the local time zone.
    --- @throws DateTime Error
    toLocalTime: (self: DateTime) -> TimeDictionary,
    --- Convert this timestamp to calendar fields in UTC.
    --- @throws DateTime Error
    toUniversalTime: (self: DateTime) -> TimeDictionary,
    --- Format the stored clock fields as an ISO 8601 string ending in `Z` (without converting to UTC).
    --- Includes 9 nanosecond digits when the subsecond part is not `0`.
    --- @throws DateTime Error
    toIsoDate: (self: DateTime) -> string,
    --- Format this timestamp in the local time zone using a `strftime`-style format string.
    --- @throws DateTime Error
    formatLocalTime: (self: DateTime, format: string) -> string,
    --- Format this timestamp in UTC using a `strftime`-style format string.
    --- @throws DateTime Error
    formatUniversalTime: (self: DateTime, format: string) -> string,
}

type TimeLib = {
    date: {
        --- Get a `DateTime` for the current wall-clock time.
        --- @throws DateTime Error
        now: () -> DateTime,
        --- Parse a date string in ISO 8601, RFC 3339, or RFC 2822 format.
        --- @throws DateTime Error
        parse: (date: string) -> DateTime,
        --- Parse an ISO 8601 date string, including date-only strings without a time part.
        --- @throws DateTime Error
        fromIsoDate: (date: string) -> DateTime,
        --- Create a `DateTime` from a Unix timestamp in seconds.
        --- @throws DateTime Error
        fromUnixTimestamp: (timestamp: number) -> DateTime,
        --- Create a `DateTime` from a Unix timestamp in milliseconds.
        --- @throws DateTime Error
        fromUnixTimestampMillis: (timestamp: number) -> DateTime,
        --- Create a `DateTime` from calendar fields in the local time zone.
        --- Omitted fields default to `1970-01-01T00:00:00.000`.
        --- @default_param year 1970
        --- @default_param month 1
        --- @default_param day 1
        --- @default_param hour 0
        --- @default_param minute 0
        --- @default_param second 0
        --- @default_param millisecond 0
        --- @throws DateTime Error
        fromLocalTime: (year: number?, month: number?, day: number?, hour: number?, minute: number?, second: number?, millisecond: number?) -> DateTime,
        --- Create a `DateTime` from calendar fields in UTC.
        --- Omitted fields default to `1970-01-01T00:00:00.000`.
        --- @default_param year 1970
        --- @default_param month 1
        --- @default_param day 1
        --- @default_param hour 0
        --- @default_param minute 0
        --- @default_param second 0
        --- @default_param millisecond 0
        --- @throws DateTime Error
        fromUniversalTime: (year: number?, month: number?, day: number?, hour: number?, minute: number?, second: number?, millisecond: number?) -> DateTime,
    },
    instant: {
        --- Capture the current steady (monotonic) timestamp for measuring elapsed time.
        --- @return [instant] 12-byte buffer (first 8 bytes store whole seconds as a native-endian `f64`, remaining 4 bytes store leftover nanoseconds as a native-endian `u32`).
        now: () -> buffer,
        --- Get the elapsed time from `before` to `after`.
        --- @return [seconds] Elapsed time in seconds.
        --- @throws [Time Error] Throws `invalid instant buffer` if either buffer is not 12 bytes.
        diff: (after: buffer, before: buffer) -> number,
        --- Get the elapsed time since the instant `since`.
        --- @return [seconds] Elapsed time in seconds.
        --- @throws [Time Error] Throws `invalid instant buffer` if `since` is not 12 bytes.
        elapsed: (since: buffer) -> number,
    },
    process: {
        --- Get CPU time used by the current process (not wall-clock time).
        --- @return [seconds] CPU time in seconds.
        now: () -> number,
    },
    thread: {
        --- Get CPU time used by the current OS thread (not wall-clock time).
        --- @return [seconds] CPU time in seconds.
        now: () -> number,
    },
    --- Get the current Unix timestamp in seconds.
    timestamp: () -> number,
    --- Get the current Unix timestamp in milliseconds.
    timestampMillis: () -> number,
}

return {} :: TimeLib;
