vim.opt.number = true
vim.opt.relativenumber = true

vim.opt.tabstop = 4      -- a real <Tab> character displays as 4 columns wide
vim.opt.softtabstop = 4  -- pressing Tab/Backspace in insert mode moves 4 columns
vim.opt.shiftwidth = 4   -- >>, <<, and auto-indent use 4 columns
vim.opt.expandtab = true -- insert spaces instead of tab characters
vim.opt.smartindent = true

vim.opt.swapfile = false
vim.opt.backup = false
vim.opt.undofile = true

vim.opt.wrap = false
vim.opt.scrolloff = 8       -- keep 8 lines visible above/below the cursor
vim.opt.signcolumn = "yes"  -- always reserve the left gutter
vim.opt.colorcolumn = "80"
vim.opt.hlsearch = false    -- don't keep matches highlighted after searching
vim.opt.incsearch = true    -- highlight matches as you type the search
vim.opt.termguicolors = true

vim.opt.updatetime = 150

vim.opt.ignorecase = true
vim.opt.smartcase = true

vim.o.winborder = "rounded"
