--- @name Globals
--- @summary Globals are available in every module.
--- The listed globals are added or modified by zune.
--- See the [Luau globals](https://luau.org/library#global-functions) for the rest.

type FileSystemLib = typeof(require("./fs"));
type ProcessLib = typeof(require("./process"));
type TestingLib = typeof(require("./testing"));
type TaskLib = typeof(require("./task"));
type NetworkLib = typeof(require("./net"));
type LuauLib = typeof(require("./luau"));
type SerdeLib = typeof(require("./serde"));
type IoLib = typeof(require("./io"));
type CryptoLib = typeof(require("./crypto"));
type RegexLib = typeof(require("./regex"));
type TimeLib = typeof(require("./time"));
type CLib = typeof(require("./c"));
type RequireLib = typeof(require("./require"));
type RandomLib = typeof(require("./random"));
type ThreadLib = typeof(require("./thread"));
type MemLib = typeof(require("./mem"));
type PlatformLib = typeof(require("./platform"));
type ConfigLib = typeof(require("./config"));
type DebugLib = typeof(require("./debug"));
type FmtLib = typeof(require("./fmt"));
type GPIOLib = typeof(require("./gpio"));
type AsciiLib = typeof(require("./ascii"));
type HashLib = typeof(require("./hash"));

local _FILE: {
    main: boolean,
}

local _RUNTIME: {
    name: "zune",
    version: {
        display: string,
        semantic: {
            major: number,
            minor: number,
            patch: number,
            build: string?,
        }
    },
}

local _LUAU: {
    version: {
        display: string,
        major: number,
        minor: number,
    },
}

local zune: {
    compiled: {
        optimize: number,
        debug: number,
        mode: "debug" | "release",
    }?,
    fs: FileSystemLib,
    process: ProcessLib,
    testing: TestingLib,
    task: TaskLib,
    net: NetworkLib,
    luau: LuauLib,
    serde: SerdeLib,
    io: IoLib,
    crypto: CryptoLib,
    regex: RegexLib,
    time: TimeLib,
    c: CLib,
    require: RequireLib,
    random: RandomLib,
    thread: ThreadLib,
    mem: MemLib,
    platform: PlatformLib,
    config: ConfigLib,
    debug: DebugLib,
    fmt: FmtLib,
    gpio: GPIOLib,
    ascii: AsciiLib,
    hash: HashLib,
}
