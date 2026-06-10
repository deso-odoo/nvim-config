local builtin = require('telescope.builtin')
local function get_visual_selection()
    vim.cmd('noau normal! "vy"')  -- Copy visual selection to register v
    local text = vim.fn.getreg('v')
    vim.fn.setreg('v', {})  -- Clear register v
    text = string.gsub(text, "\n", "")  -- Remove newlines
    return text
end
vim.keymap.set('n', '<leader>pf', builtin.find_files, {})
vim.keymap.set('n', '<leader>ff', function()
    builtin.find_files({
        find_command = { 'fd', '--type', 'f', '--strip-cwd-prefix', '--search-path', '.', '--base-name' }
    })
end, {})
vim.keymap.set('n', '<C-p>', builtin.git_files, {})
--vim.keymap.set('n', '<leader>ps', function()
--	builtin.grep_string({ search = vim.fn.input("Grep > ") });
vim.keymap.set({'n', 'v'}, '<leader>ps', function()
    local search_term = ''
    if vim.fn.mode() == 'v' then
        search_term = get_visual_selection()
    else
        search_term = vim.fn.input("Grep > ")
    end
    builtin.grep_string({
        search = search_term,
        layout_strategy = 'vertical',
        layout_config = { width = 0.8 },
    })
end)
