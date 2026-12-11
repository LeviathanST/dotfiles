return {
  "nvim-java/nvim-java",
  config = function()
    require("java").setup({
      jdk = {
        auto_install = true,
        version = "25",
      },
    })

    vim.lsp.config("jdtls", {
      settings = {
        java = {
          import = {
            gradle = {
              version = "9.5.1",
              home = "",
            },
          },
        },
      },
    })

    vim.api.nvim_create_autocmd("LspAttach", {
      group = vim.api.nvim_create_augroup("java_on_attach", { clear = true }),
      callback = function(args)
        local client = vim.lsp.get_client_by_id(args.data.client_id)
        if client and client.name == "jdtls" then
          require("util").on_attach(nil, args.buf)
        end
      end,
    })

    vim.lsp.enable("jdtls")
  end,
}
