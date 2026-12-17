--- @name Testing
--- @global `zune.testing`
--- @summary Low-level runtime hooks for tracking test runs and counters.

type __0__ = typeof(nil);

export type TestingResults = {
    start: number?,
    finish: number?,
    failed: number,
    skipped: number,
    total: number,
}

type TestingLib = {
    --- Get the current test run counters and reset them.
    --- `start` and `finish` are set when a run was started with `start()`.
    consumeResults: () -> TestingResults,
    --- Add to the failed-test counter.
    --- @param amt Amount to add.
    --- @default_param amt 1
    addFailed: (amt: number?) -> (),
    --- Add to the skipped-test counter.
    --- @param amt Amount to add.
    --- @default_param amt 1
    addSkipped: (amt: number?) -> (),
    --- Add to the total-test counter.
    --- @param amt Amount to add.
    --- @default_param amt 1
    addCount: (amt: number?) -> (),
    --- Register a callback to run when the test run finishes.
    --- Returning `true` from the callback hides failure reporting in `consumeResults`.
    ---
    --- (Main thread only.)
    onComplete: (callback: (result: TestingResults) -> boolean?) -> (),
    --- Start a test run and its timer.
    --- Does nothing if a test run has already started.
    start: () -> (),
}

return {} :: TestingLib;
