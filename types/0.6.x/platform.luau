--- @name Platform
--- @global `zune.platform`
--- @summary Inspect build-target platform info and host system details.

type __0__ = typeof(nil);

export type PlatformCPUArchitecture =
    | "aarch64"
    | "x86_64"
    -- | "x86"
    -- | "arm"
    -- | "aarch64_be"
    -- | "aarch64_32"
    -- | "riscv32"
    | "riscv64"
    -- | "wasm32"
    -- | "wasm64"
    -- | "armeb"
    -- | "arc"
    -- | "avr"
    -- | "bpfel"
    -- | "bpfeb"
    -- | "csky"
    -- | "dxil"
    -- | "hexagon"
    -- | "loongarch32"
    -- | "loongarch64"
    -- | "m68k"
    -- | "mips"
    -- | "mipsel"
    -- | "mips64"
    -- | "mips64el"
    -- | "msp430"
    -- | "powerpc"
    -- | "powerpcle"
    -- | "powerpc64"
    | "powerpc64le"
    -- | "r600"
    -- | "amdgcn"
    -- | "sparc"
    -- | "sparc64"
    -- | "sparcel"
    -- | "s390x"
    -- | "tce"
    -- | "tcele"
    -- | "thumb"
    -- | "thumbeb"
    -- | "xcore"
    -- | "xtensa"
    -- | "nvptx"
    -- | "nvptx64"
    -- | "le32"
    -- | "le64"
    -- | "amdil"
    -- | "amdil64"
    -- | "hsail"
    -- | "hsail64"
    -- | "spir"
    -- | "spir64"
    -- | "spirv"
    -- | "spirv32"
    -- | "spirv64"
    -- | "kalimba"
    -- | "shave"
    -- | "lanai"
    -- | "renderscript32"
    -- | "renderscript64"
    -- | "ve"
    -- | "spu_2"

export type PlatformOS =
    | "linux"
    | "windows"
    | "macos"
    -- | "freestanding"
    -- | "ananas"
    -- | "cloudabi"
    -- | "dragonfly"
    | "freebsd"
    -- | "fuchsia"
    -- | "ios"
    -- | "kfreebsd"
    -- | "lv2"
    | "netbsd"
    | "openbsd"
    -- | "solaris"
    -- | "uefi"
    -- | "zos"
    -- | "haiku"
    -- | "minix"
    -- | "rtems"
    -- | "nacl"
    -- | "aix"
    -- | "cuda"
    -- | "nvcl"
    -- | "amdhsa"
    -- | "ps4"
    -- | "ps5"
    -- | "elfiamcu"
    -- | "tvos"
    -- | "watchos"
    -- | "driverkit"
    -- | "visionos"
    -- | "mesa3d"
    -- | "contiki"
    -- | "amdpal"
    -- | "hermit"
    -- | "hurd"
    -- | "wasi"
    -- | "emscripten"
    -- | "shadermodel"
    -- | "liteos"
    -- | "serenity"
    -- | "opencl"
    -- | "glsl450"
    -- | "vulkan"
    -- | "plan9"
    -- | "illumos"
    -- | "other"

export type PlatformABI =
    | "none"
    | "gnu"
    | "gnuabin32"
    | "gnuabi64"
    | "gnueabi"
    | "gnueabihf"
    | "gnuf32"
    | "gnusf"
    | "gnux32"
    | "code16"
    | "eabi"
    | "eabihf"
    | "ilp32"
    | "android"
    | "androideabi"
    | "musl"
    | "muslabin32"
    | "muslabi64"
    | "musleabi"
    | "musleabihf"
    | "muslf32"
    | "muslsf"
    | "muslx32"
    | "msvc"
    | "itanium"
    | "cygnus"
    | "simulator"
    | "macabi"
    | "ohos"
    | "ohoseabi"

type PlatformLib = {
    --- Operating system the runtime was built for.
    os: PlatformOS,
    --- Application binary interface (ABI) the runtime was built for.
    abi: PlatformABI,
    --- CPU architecture and byte order info.
    cpu: {
        --- CPU architecture the runtime was built for.
        --- Custom builds may report architectures beyond the official release targets.
        arch: PlatformCPUArchitecture,
        --- Byte order of the target CPU architecture.
        endian: "big" | "little",
    },
    --- Async I/O backend currently active in the runtime.
    async: "io_uring" | "epoll" | "kqueue" | "iocp",

    --- Get an estimate of free system memory.
    --- Includes inactive pages on macOS, and matches `getTotalMemory` on Windows.
    --- @return [megabytes] Estimated free system memory, in megabytes.
    --- @throws Platform Error
    getFreeMemory: () -> number,
    --- Get the total installed physical memory.
    --- @return [megabytes] Total installed physical memory, in megabytes.
    --- @throws Platform Error
    getTotalMemory: () -> number,
    --- Get the system's memory page size.
    --- @return [bytes] Page size, in bytes.
    getPageSize: () -> number,
    --- Get the OS kernel name (`Linux`, `Darwin`, `Windows`, `FreeBSD`, `OpenBSD`, or `NetBSD`) followed by its release version.
    --- @throws Platform Error
    getKernelVersion: () -> string,
    --- Get the host name of the current machine.
    --- @throws Platform Error
    getHostName: () -> string,
}

return {} :: PlatformLib;
