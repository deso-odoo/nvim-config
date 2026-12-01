-- Bootstrap lazy.nvim (clones it on first launch if missing)
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
    vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "https://github.com/folke/lazy.nvim.git",
        "--branch=stable",
        lazypath,
    })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
    -- Telescope
    {
        "nvim-telescope/telescope.nvim",
        tag = "0.1.5",
        dependencies = { "nvim-lua/plenary.nvim" },
    },

    -- Treesitter (pinned to master: the new default branch rewrote the API
    -- and would break after/plugin/treesitter.lua)
    {
        "nvim-treesitter/nvim-treesitter",
        branch = "master",
        build = ":TSUpdate",
    },
    {
        "nvim-treesitter/nvim-treesitter-textobjects",
        branch = "master",
    },

    "theprimeagen/harpoon",
    "mbbill/undotree",
    "tpope/vim-fugitive",

    -- LSP + completion (lsp-zero v1.x, matching after/plugin/lsp.lua)
    {
        "VonHeikemen/lsp-zero.nvim",
        branch = "v1.x",
        dependencies = {
            -- LSP Support
            -- Pinned: lsp-zero v1.x uses the legacy require('lspconfig')
            -- framework, which lspconfig deprecated (noisy warning) starting in
            -- v2.6.0. v2.5.0 is the last release before that. Remove the pin
            -- if/when you upgrade lsp-zero to v3+.
            { "neovim/nvim-lspconfig", tag = "v2.5.0" },
            "williamboman/mason.nvim",
            "williamboman/mason-lspconfig.nvim",

            -- Autocompletion
            "hrsh7th/nvim-cmp",
            "hrsh7th/cmp-buffer",
            "hrsh7th/cmp-path",
            "saadparwaiz1/cmp_luasnip",
            "hrsh7th/cmp-nvim-lsp",
            "hrsh7th/cmp-nvim-lua",

            -- Snippets
            "L3MON4D3/LuaSnip",
            "rafamadriz/friendly-snippets",
        },
    },

    -- Odoo language server config (provides lsp/odoo_ls.lua; enabled in
    -- after/plugin/lsp.lua). The plugin doesn't ship the server: the binary
    -- and typeshed are unpacked from https://github.com/odoo/odoo-ls/releases
    -- into ~/.local/share/nvim/odoo/.
    "odoo/odoo-neovim",

    {
        "lewis6991/gitsigns.nvim",
        dependencies = { "nvim-lua/plenary.nvim" },
        config = function()
            require("gitsigns").setup()
        end,
    },

    {
        "morhetz/gruvbox",
        lazy = false,
        priority = 1000, -- load the colorscheme before everything else
        config = function()
            vim.cmd("colorscheme gruvbox")
        end,
    },

    {
        "nvim-lualine/lualine.nvim",
        -- nvim-web-devicons intentionally omitted: no Nerd Font installed, so
        -- icons would render as tofu boxes. Telescope also keys off whether
        -- devicons is installed, so leaving it out disables file icons there
        -- too. Re-add it (and flip the flags below) once a Nerd Font is set up.
        config = function()
            require("lualine").setup({
                options = {
                    icons_enabled = false,
                    section_separators = "",
                    component_separators = "|",
                },
            })
        end,
    },

    "APZelos/blamer.nvim",
    "sbdchd/neoformat",
    {
        "github/copilot.vim",
        -- system `node` is v18 (too old for Copilot); pin to the nvm-installed
        -- v22 binary directly so it doesn't depend on nvm being sourced in
        -- whatever environment nvim was launched from.
        init = function()
            vim.g.copilot_node_command = vim.fn.expand("~/.nvm/versions/node/v22.23.2/bin/node")
        end,
    },
    "sphamba/smear-cursor.nvim",
}, {
    -- Don't auto-check for plugin updates; run :Lazy when you want to.
    checker = { enabled = false },
})
