--- @name Random
--- @global `zune.random`
--- @summary Create and manage random number generators (PRNGs).

type __0__ = typeof(nil);

--- @class
--- @summary A stateful random number generator.
---
--- ```luau
--- local rng = zune.random.new(42)
--- print(rng:nextNumber())      -- [0, 1)
--- print(rng:nextInteger(1, 6)) -- 1..6
--- ```
type Random = {
    --- Generate a random float in `[0, 1)` when called with no arguments, or in `[min, max)` when `min` and `max` are given.
    --- If `min` is greater than `max`, the bounds are swapped automatically.
    --- Both `min` and `max` must be given together.
    nextNumber:
        & ((self: Random) -> number)
        & ((self: Random, min: number, max: number) -> number),
    --- Generate a random integer in the inclusive range `[min, max]`.
    --- If `min` is greater than `max`, the bounds are swapped automatically.
    nextInteger: (self: Random, min: number, max: number) -> number,
    --- Generate a random boolean (`true` or `false`).
    nextBoolean: (self: Random) -> boolean,
    --- Clone this generator with a separate copy of its current state.
    clone: (self: Random) -> Random,
}

type RandomNewFn = (seed: number?) -> Random;
type RandomConstructor = {
    --- Create a new generator using this algorithm.
    --- @param seed Optional seed. Uses the system clock and runtime state when omitted.
    --- @throws Memory Error
    new: RandomNewFn,
}

type RandomLib = {
    --- Create a new default (`LuauPcg32`) random generator.
    --- @param seed Optional seed. Uses the system clock and runtime state when omitted.
    --- @throws Memory Error
    new: RandomNewFn,
    LuauPcg32: RandomConstructor,
    Isaac64: RandomConstructor,
    Pcg32: RandomConstructor,
    Xoroshiro128: RandomConstructor,
    Xoshiro256: RandomConstructor,
    Sfc64: RandomConstructor,
    RomuTrio: RandomConstructor,
}

return {} :: RandomLib;
