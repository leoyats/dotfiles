-- ~/.config/yazi/init.lua — plugin setup (plugins: package.toml, `ya pkg install`)
require("full-border"):setup { set = "rounded" }
require("git"):setup { order = 1500 }
require("image-view"):setup { mode = "fit" } -- start mode: fit | width | height | original
require("smart-enter"):setup { open_multi = true } -- open every selected file, not only the hovered one
