vim.keymap.set("n", "<leader>gs", vim.cmd.Git);

-- Open commit in browser
vim.api.nvim_create_user_command("BlameOpenCommit", function()
    local line = vim.fn.getline(".")
    local commit_hash = line:match("^%x+")

    if not commit_hash or #commit_hash < 6 then
        return
    end

    local origin = vim.fn.system("git config --get remote.origin.url"):gsub("\n", "")
    local user_repo = origin:match("github.com[:/](.-)%.git$")
    if (not user_repo) then
        return
    end

    local url = "https://github.com/" .. user_repo .. "/commit/" .. commit_hash
    vim.fn.jobstart({"xdg-open", url}, {detach = true})
end, {nargs = 0})
vim.keymap.set("n", "<leader>gco", ":BlameOpenCommit<CR>", { silent = true, desc = "Open commit in browser" })
