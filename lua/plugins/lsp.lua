return {
  {
    "mason-org/mason.nvim",
    config = function()
      require("mason").setup()
    end,
  },
  {
    "neovim/nvim-lspconfig",
    dependencies = { "mason-org/mason.nvim" },
    config = function()
      vim.lsp.config("basedpyright", {
        settings = {
          basedpyright = {
            analysis = { typeCheckingMode = "basic" },
          },
        },
      })

      vim.lsp.config("lua_ls", {
        settings = {
          Lua = { diagnostics = { globals = { "vim" } } },
        },
      })

      vim.lsp.enable({ "basedpyright", "lua_ls", "ts_ls" })

      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(args)
          local function map(keys, fn, desc)
            vim.keymap.set("n", keys, fn, { buffer = args.buf, desc = desc })
          end
          map("gd", vim.lsp.buf.definition, "Go to definition")
          map("<leader>vws", vim.lsp.buf.workspace_symbol, "Workspace symbols")
        end,
      })

      vim.diagnostic.config({
        virtual_lines = { current_line = true },
        severity_sort = true,
      })
    end,
  },
}
