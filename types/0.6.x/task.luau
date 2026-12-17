--- @name Task
--- @global `zune.task`
--- @summary Schedule, delay, and manage Luau coroutines on zune's task scheduler.

type __0__ = typeof(nil);

type TaskLib = {
    --- Remove `thread` from the scheduler and close it if it is suspended or finished.
    --- A thread currently on the call stack is left untouched.
    --- @throws [Thread Error] Throws if `thread` is currently running.
    cancel: (thread: thread) -> (),
    --- Schedule `f` to run at the end of the current scheduler frame, after the calling thread yields.
    defer: <A..., R...>(f: ((A...) -> R...) | thread, A...) -> thread,
    --- Schedule `f` to run after `sec` seconds.
    delay: <A..., R...>(sec: number, f: ((A...) -> R...) | thread, A...) -> thread,
    --- Start `f` immediately on a new scheduled thread and return that thread.
    spawn: <A..., R...>(f: ((A...) -> R...) | thread, A...) -> thread,
    --- Start `f` immediately on a new scheduled thread with a time limit before timing out, and return that thread.
    --- If the thread runs continuously past `sec` without yielding, an `execution timeout` error is raised inside the spawned thread (not thrown to the caller of `task.limit`).
    --- @param sec Max continuous runtime in seconds without yielding (must be greater than `0`). Time spent yielded does not count.
    --- @throws [Luau Error] Throws `invalid timeout` if `sec` is less than or equal to `0`.
    limit: <A..., R...>(sec: number, f: ((A...) -> R...) | thread, A...) -> thread,
    --- Yield the current thread for `sec` seconds.
    --- @default_param sec 0
    --- @return [elapsed] Actual elapsed wait time in seconds.
    wait: (sec: number?) -> number,
    --- Count the tasks currently tracked by the scheduler.
    --- When given a `kinds` string, each character selects a count in order:
    --- - `s` — Sleeping tasks.
    --- - `d` — Deferred tasks.
    --- - `w` — Awaiting tasks.
    --- - `t` — Internal tasks.
    --- @return [counts] Total task count across all kinds when `kinds` is omitted, or one count per character in `kinds`.
    --- @throws [Luau Error] Throws if `kinds` is longer than 4 characters or contains an unknown character.
    count: (() -> number) & ((kinds: string) -> ...number),
}

return {} :: TaskLib;
