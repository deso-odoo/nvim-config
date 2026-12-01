return {
  {
    "lewis6991/gitsigns.nvim",
    config = function()
      require("gitsigns").setup({
        current_line_blame = true,
      })

      local gs = require("gitsigns")
      vim.keymap.set("n", "]h", function() gs.nav_hunk("next") end, { desc = "Next hunk" })
      vim.keymap.set("n", "[h", function() gs.nav_hunk("prev") end, { desc = "Prev hunk" })
      vim.keymap.set("n", "<leader>hp", gs.preview_hunk, { desc = "Preview hunk" })
    end,
  },
  {
    "tpope/vim-fugitive",
    config = function()
      -- 1. Keymap: open fugitive's status window
      vim.keymap.set("n", "<leader>gs", vim.cmd.Git, { desc = "Git status" })

      -- 2. Command: open the commit under the cursor on GitHub
      vim.api.nvim_create_user_command("BlameOpenCommit", function()
        local hash = vim.api.nvim_get_current_line():match("^%x+")
        if not hash or #hash < 7 then
          vim.notify("No commit hash on this line", vim.log.levels.WARN)
          return
        end

        local remote = vim.trim(vim.fn.system({ "git", "remote", "get-url", "origin" }))
        local repo = remote:match("github%.com[:/](.-)%.git$")
          or remote:match("github%.com[:/](.+)$")
        if not repo then
          vim.notify("Not a GitHub remote: " .. remote, vim.log.levels.WARN)
          return
        end

        vim.ui.open("https://github.com/" .. repo .. "/commit/" .. hash)
      end, {})

      -- 3. Autocommand: map <leader>gco only inside blame windows
      vim.api.nvim_create_autocmd("FileType", {
        pattern = "fugitiveblame",
        callback = function(args)
          vim.keymap.set("n", "<leader>gco", "<cmd>BlameOpenCommit<CR>", {
            buffer = args.buf,
            desc = "Open commit on GitHub",
          })
        end,
      })
    end,
  },
}
