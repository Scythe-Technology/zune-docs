--- @name Multi Threading
--- @global `zune.thread`
--- @summary Run parallel Luau worker threads and share data with messages, mutexes, lanes, and shared values.

type __0__ = typeof(nil);

--- @class
--- @summary A worker OS thread running an isolated Luau VM state.
---
--- ```luau
--- local worker = zune.thread.fromModule("./worker.luau")
--- worker:start()
--- worker:send("ping")
--- print(worker:receive())
--- worker:join()
--- ```
type Thread = {
    --- Start running the worker thread.
    --- @throws [Thread Error] Throws `thread running or dead` unless the thread's status is `"ready"`.
    start: (self: Thread) -> (),
    --- Yield until the worker thread finishes.
    --- Returns immediately if the thread is still `"ready"` or already `"dead"`.
    join: (self: Thread) -> (),
    --- Get the current status of the worker thread.
    status: (self: Thread) -> "ready" | "running" | "dead",
    --- Receive values sent by the worker thread, yielding until a message is available.
    --- @throws Thread Error
    --- @throws Memory Error
    receive: (self: Thread) -> ...any,
    --- Try to receive values sent by the worker thread without yielding.
    --- @return [ok] `true` if a message was waiting, or `false` otherwise.
    --- @return [values] Received values when `ok` is `true`.
    --- @throws Thread Error
    --- @throws Memory Error
    tryReceive: (self: Thread) -> (boolean, ...any),
    --- Send one or more values to the worker thread.
    --- @param ...any Values to send to the worker thread.
    --- @throws Thread Error
    --- @throws Memory Error
    send: (self: Thread, ...any) -> (),
}

--- @class
--- @summary A named mutex lock shared across worker threads.
---
--- ```luau
--- local mu = zune.thread.createMutex("counter")
--- mu:lock()
--- -- critical section
--- mu:unlock()
--- ```
type ThreadMutex = {
    --- Lock the mutex.
    --- Mutexes from `createMutex` yield until locked, while mutexes from `createHardMutex` block the OS thread.
    --- @throws [Thread Error] For `createHardMutex`, throws `already locked` if the current thread already holds this mutex.
    lock: (self: ThreadMutex) -> (),
    --- Unlock the mutex.
    --- @throws [Thread Error] Throws `not locked` if the current thread does not hold this mutex.
    unlock: (self: ThreadMutex) -> (),
}

--- @class
--- @summary A named message queue shared across threads (multiple senders and receivers).
---
--- ```luau
--- local lane = zune.thread.createLane("jobs")
--- lane:send("task-1")
--- print(lane:receive()) -- "task-1"
--- ```
type ThreadLane = {
    --- Push one or more values into the lane.
    --- @throws Thread Error
    send: (self: ThreadLane, ...any) -> (),
    --- Take the next message from the lane, yielding until one is available.
    --- @throws Thread Error
    receive: (self: ThreadLane) -> ...any,
    --- Try to take a message from the lane without yielding.
    --- @return [ok] `true` if a message was available, or `false` otherwise.
    --- @return [values] Received values when `ok` is `true`.
    --- @throws Thread Error
    --- @throws Memory Error
    tryReceive: (self: ThreadLane) -> (boolean, ...any),
}

--- @class
--- @summary A named shared value slot accessible across threads.
---
--- ```luau
--- local counter = zune.thread.createValue("hits")
--- counter:set(0)
--- counter:update(function(n)
---     return n + 1
--- end)
--- print(counter:get()) -- 1
--- ```
type ThreadValue = {
    --- Store `value` in the slot safely across threads, yielding until it can write.
    set: (self: ThreadValue, value: any) -> (),
    --- Get the current value stored in the slot without yielding.
    get: (self: ThreadValue) -> any,
    --- Lock the slot (yielding if needed), call `callback` with the current value, and store what it returns.
    --- @throws Thread Error
    update: (self: ThreadValue, callback: (current: any) -> any) -> (),
}

export type ThreadLoadOptions = {
    --- Chunk name shown in worker stack traces and debug info.
    --- @default "(thread)"
    chunk_name: string?,
    --- Enable native codegen when supported and both JIT and the runtime default are enabled.
    --- @default true
    native_code_gen: boolean?,
}

type ThreadLib = {
    --- Create a new worker `Thread` in the `"ready"` state from a Luau module.
    --- @param module Module path resolved relative to the calling file (following `require` rules).
    --- @throws Luau Error
    --- @throws Require Error
    --- @throws Memory Error
    fromModule: (module: string) -> Thread,
    --- Create a new worker `Thread` in the `"ready"` state from compiled Luau bytecode.
    --- @throws [Luau Error] Throws if the bytecode is invalid.
    fromBytecode: (bytecode: string | buffer, opts: ThreadLoadOptions?) -> Thread,
    --- Receive values sent by the parent thread to this worker, yielding if no message is waiting.
    --- @throws [Thread Error] Throws `current context is not a thread` when called on the main thread.
    receive: () -> ...any,
    --- Try to receive values from the parent thread without yielding.
    --- @return [ok] `true` if a message was waiting, or `false` otherwise.
    --- @return [values] Received values when `ok` is `true`.
    --- @throws [Thread Error] Throws `current context is not a thread` when called on the main thread.
    tryReceive: () -> (boolean, ...any),
    --- Send one or more values from this worker thread back to its parent thread.
    --- @throws [Thread Error] Throws `current context is not a thread` when called on the main thread.
    send: (...any) -> (),
    --- Get the number of logical CPU cores visible to the runtime.
    --- @return [count] Logical CPU core count, or `1` if it cannot be determined.
    getCpuCount: () -> number,
    --- `true` when running inside a worker thread, or `false` on the main thread.
    isThread: boolean,

    --- Get or create a named async mutex shared across threads.
    createMutex: (name: string) -> ThreadMutex,
    --- Get or create a named blocking OS mutex shared across threads.
    createHardMutex: (name: string) -> ThreadMutex,
    --- Get or create a named message lane shared across threads.
    createLane: (name: string) -> ThreadLane,
    --- Get or create a named shared value slot across threads.
    createValue: (name: string) -> ThreadValue,
}

return {} :: ThreadLib;
