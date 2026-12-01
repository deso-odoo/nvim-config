return {
  "nvim-treesitter/nvim-treesitter-textobjects",
  branch = "main",
  dependencies = { "nvim-treesitter/nvim-treesitter" },
  config = function()
    require("nvim-treesitter-textobjects").setup({
        select = { lookahead = true },
    })

    local select = require("nvim-treesitter-textobjects.select")
    local function map(keys, capture)
      vim.keymap.set({ "x", "o" }, keys, function()
        select.select_textobject(capture, "textobjects")
      end, { desc = capture })
    end

    map("af", "@function.outer")
    map("if", "@function.inner")
    map("ac", "@call.outer")
    map("ic", "@call.inner")
  end,
}
