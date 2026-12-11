return {
  settings = {
    basedpyright = {
      analysis = {
        extraPaths = { "./src" },
        typeCheckingMode = "strict",
        autoSearchPaths = true,
        useLibraryCodeForTypes = true,
        diagnosticMode = "workspace",
      },
    },
  },
}
