return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = ":TSUpdate",
  config = function()
    require("nvim-treesitter").setup({})
    require("nvim-treesitter").install({
      "python", "javascript", "xml", "html", "css", "scss", "json",
      "lua", "vim", "vimdoc", "query", "bash",
      "markdown", "markdown_inline", "gitcommit", "diff",
    })
    vim.api.nvim_create_autocmd("FileType", {
      callback = function(args)
        pcall(vim.treesitter.start, args.buf)
      end,
    })
  end,
}
