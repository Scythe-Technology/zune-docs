--- @name Process
--- @global `zune.process`
--- @summary Spawn child processes, inspect the current process, read environment variables, and handle OS signals.

type __0__ = typeof(nil);
type File = typeof(nil :: any);

type OpenFileOptions = typeof(nil :: any);

export type ProcessOptions = {
    --- Working directory for the child process. Inherits the current working directory when omitted.
    cwd: string?,
    --- Replace the child's environment variables.
    --- When omitted, inherits the process startup environment (not `process.env`).
    env: { [string]: string }?,
    --- Run the command through a shell, joining `args` with spaces:
    --- - `true` — `powershell -c` on Windows, `/bin/sh -c` elsewhere.
    --- - `"sh"` or `"/bin/sh"` — `/bin/sh -c`.
    --- - `"bash"` — `bash -c`.
    --- - `"ps"` or `"powershell"` — `powershell -c`.
    --- - `"pwsh"` or `"powershell-core"` — `pwsh -c`.
    --- - `"cmd"` — `cmd /c`.
    --- - Any other string is run directly as the shell executable.
    shell: (boolean | string)?,
    --- How to handle child `stdin` (`"inherit"`, `"pipe"`, or `"ignore"`).
    --- Defaults to `"pipe"` for `create`, while `run` treats `"pipe"` as `"ignore"`.
    stdin: ("inherit" | "pipe" | "ignore")?,
    --- How to handle child `stdout` (`"inherit"`, `"pipe"`, or `"ignore"`).
    --- @default "pipe"
    stdout: ("inherit" | "pipe" | "ignore")?,
    --- How to handle child `stderr` (`"inherit"`, `"pipe"`, or `"ignore"`).
    --- @default "pipe"
    stderr: ("inherit" | "pipe" | "ignore")?,
}

export type ProcessResult = {
    --- `true` only when `kind` is `"exited"` and `code` is `0`.
    ok: boolean,
    --- Exit code, signal number, or wait failure code (`0` canceled, `1` not found, `2` resources, `3` unexpected).
    code: number,
    kind: "exited" | "signal" | "error",
}

export type ProcessRunResult = ProcessResult & {
    --- Captured `stdout` when configured as `"pipe"` (capped at 1 GiB / `1073741824` bytes).
    stdout: buffer?,
    --- Captured `stderr` when configured as `"pipe"` (capped at 1 GiB / `1073741824` bytes).
    stderr: buffer?,
}

export type ProcessMemoryUsage = {
    --- Current memory usage (RSS), in bytes. Reports peak RSS on FreeBSD, OpenBSD, and NetBSD.
    rss: number,
    --- Peak memory usage (RSS), in bytes.
    peak_rss: number,
}

--- @class
--- @summary A running or completed child process spawned by `process.create`.
---
--- ```luau
--- local child = zune.process.create("echo", { "hello" })
--- local res = child:wait()
--- print(res.ok, res.code)
--- ```
type ProcessChild = {
    --- Process ID. On Windows, this is the native handle address rather than the Win32 PID.
    pid: number,
    stdin: File?,
    stdout: File?,
    stderr: File?,
    --- Yield until the child process exits and return its status.
    --- Returns immediately if the child has already exited. Wait failures are reported with `kind == "error"`.
    wait: (self: ProcessChild) -> ProcessResult,
    --- Send `signal` to the child process, yield until it exits, and return its status.
    --- @param signal Signal name to send. Ignored on Windows, where the resulting signal code is `1`.
    --- @default_param signal "TERM"
    --- @throws Process Error
    kill: (self: ProcessChild, signal: ("TERM" | "KILL" | "INT" | "HUP" | "QUIT" | "USR1" | "USR2")?) -> ProcessResult,
}

type ProcessLib = {
    --- Get the path of the currently running executable.
    --- @throws [Process Error] Throws `UnsupportedPlatform` on unsupported hosts.
    getExePath: () -> string,
    --- Open the currently running executable as a `File` handle.
    --- @throws IO Error
    openExeFile: (opts: OpenFileOptions?) -> File,

    --- Command-line arguments passed to the current script.
    args: { string },
    --- Table of process environment variables, loaded in order (later entries override earlier ones):
    --- - Startup process environment.
    --- - `.env` in the current working directory.
    --- - `.env.production`, `.env.development`, or `.env.test` when startup `LUAU_ENV` is `PRODUCTION`, `DEVELOPMENT`, or `TEST`.
    --- - `.env.local` in the current working directory.
    ---
    --- Missing files are skipped, and a malformed line stops parsing the rest of that file.
    --- @throws [IO Error] Throws if an existing `.env` file cannot be read.
    env: { [string]: string },
    --- Reload environment variables from the startup environment and `.env` files into a new table without changing `process.env`.
    --- Follows the same loading rules as `process.env`.
    --- @throws [IO Error] Throws if an existing `.env` file cannot be read.
    loadEnv: () -> { [string]: string },
    --- Get the OS process ID of the current process.
    pid: () -> number,
    --- Get the current and peak memory usage (RSS) of this process, in bytes.
    --- On FreeBSD, OpenBSD, and NetBSD, both fields report peak RSS.
    --- @throws Platform Error
    memoryUsage: () -> ProcessMemoryUsage,
    --- Start a child process and return a `ProcessChild` handle without waiting for it to exit.
    --- @throws [Process Error] Throws `unsupported platform` on hosts that cannot spawn processes.
    create: (exec: string, args: {string}?, opts: ProcessOptions?) -> ProcessChild,
    --- Start a child process, yield until it exits, and return its exit status along with any captured output.
    --- @throws Process Error
    run: (exec: string, args: {string}?, opts: ProcessOptions?) -> ProcessRunResult,
    --- Exit the current process immediately and never return.
    --- @param code Exit status code (truncated to 8 bits).
    exit: (code: number) -> never,
    --- Register a handler for `INT` or `TERM`, replacing any previously registered handler for that signal.
    ---
    --- (Main thread only.)
    --- @throws Process Error
    --- @throws Thread Error
    onSignal: (signal: "INT" | "TERM", callback: () -> ()) -> (),
}

return {} :: ProcessLib;
