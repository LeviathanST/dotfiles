return {
  -- The Lua half only. Comments go out through `hc` from any nvim in a Herdr
  -- terminal, so there is no Rust binary, no mod and no keys.json change.
  -- The queue that waits for a working agent lives in config/herdr-queue.lua.
  "ChmaraX/herdr-nvim",
  opts = { keymaps = false },
  config = function(_, opts)
    require("herdr-nvim").setup(opts)
    require("config.herdr-comment-clamp").install()
    require("config.herdr-queue").install({ timeout = 120 })
    require("config.herdr-review").setup()
  end,
}
