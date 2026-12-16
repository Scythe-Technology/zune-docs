local pkg = require("@zune/package")

return {
    name = "zune-docs",
    version = "0.0.0",
    build = function(b: pkg.Build)
        b.bind({
            luau = {
                aliases = {
                    zune = b.std(),
                },
            },
        })
    end,
}
