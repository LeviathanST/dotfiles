return {
  cmd = require("config.lsp.luau").cmd,

  settings = {
    ["luau-lsp"] = {
      platform = {
        type = "roblox",
      },

      types = {
        -- Matches the luau-lsp VS Code extension default. Swap to "None" if the
        -- plugin-only APIs in autocomplete get noisy — this project is a game,
        -- not a plugin.
        robloxSecurityLevel = "PluginSecurity",
      },

      sourcemap = {
        enabled = true,
        -- No VS Code client here to generate it, so we run
        --   rojo sourcemap --include-non-scripts --watch default.project.json --output sourcemap.json
        -- ourselves (scripts/dev.sh) and let the server watch the file.
        autogenerate = false,
        rojoProjectFile = "default.project.json",
        sourcemapFile = "sourcemap.json",
        includeNonScripts = true,
      },

      diagnostics = {
        -- DataModel instance types resolve to `any` in diagnostics unless this is
        -- on. Off keeps false positives down; autocomplete and hover still resolve.
        strictDatamodelTypes = false,
      },
    },
  },
}
