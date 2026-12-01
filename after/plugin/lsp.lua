local lsp = require("lsp-zero")

lsp.preset("recommended")

lsp.ensure_installed({'rust_analyzer', 'pyright', 'ts_ls'})

-- Fix Undefined global 'vim'
lsp.nvim_workspace()


local cmp = require('cmp')
local cmp_select = {behavior = cmp.SelectBehavior.Select}
local cmp_mappings = lsp.defaults.cmp_mappings({
  ['<C-p>'] = cmp.mapping.select_prev_item(cmp_select),
  ['<C-n>'] = cmp.mapping.select_next_item(cmp_select),
  ['<C-y>'] = cmp.mapping.confirm({ select = true }),
  ["<C-Space>"] = cmp.mapping.complete(),
})

cmp_mappings['<Tab>'] = nil
cmp_mappings['<S-Tab>'] = nil

lsp.setup_nvim_cmp({
  mapping = cmp_mappings
})

lsp.set_preferences({
    suggest_lsp_servers = false,
    sign_icons = {
        error = 'E',
        warn = 'W',
        hint = 'H',
        info = 'I'
    }
})

local function on_attach(client, bufnr)
  local opts = {buffer = bufnr, remap = false}

  vim.keymap.set("n", "gd", function() vim.lsp.buf.definition() end, opts)
  vim.keymap.set("n", "K", function() vim.lsp.buf.hover() end, opts)
  vim.keymap.set("n", "<leader>vws", function() vim.lsp.buf.workspace_symbol() end, opts)
  vim.keymap.set("n", "<leader>vd", function() vim.diagnostic.open_float() end, opts)
  vim.keymap.set("n", "[d", function() vim.diagnostic.goto_next() end, opts)
  vim.keymap.set("n", "]d", function() vim.diagnostic.goto_prev() end, opts)
  vim.keymap.set("n", "<leader>vca", function() vim.lsp.buf.code_action() end, opts)
  vim.keymap.set("n", "<leader>vrr", function() vim.lsp.buf.references() end, opts)
  vim.keymap.set("n", "<leader>vrn", function() vim.lsp.buf.rename() end, opts)
  vim.keymap.set("i", "<C-h>", function() vim.lsp.buf.signature_help() end, opts)
end

lsp.on_attach(on_attach)

-- Odoo trees are marked by an odools.toml (~/odoo/odools.toml).
local function odoo_root(source)
  return vim.fs.root(source, "odools.toml")
end

-- In Odoo trees odoo_ls handles navigation, hover and completion for Python
-- and JS (its JS side runs its own Odoo-aware tsserver). pyright/ts_ls keep
-- only what odoo_ls lacks there (rename, signature help, code actions);
-- otherwise gd gets two identical results and opens quickfix.
local function defer_to_odoo_ls(client, bufnr)
  if not odoo_root(bufnr) then return end
  local caps = client.server_capabilities
  caps.definitionProvider = false
  caps.declarationProvider = false
  caps.hoverProvider = false
  caps.referencesProvider = false
  caps.completionProvider = nil
  caps.documentSymbolProvider = false
  caps.workspaceSymbolProvider = false
end

lsp.configure("ts_ls", {on_attach = defer_to_odoo_ls})

lsp.configure("pyright", {
  on_attach = defer_to_odoo_ls,
  -- pyright doesn't understand the ORM, so in Odoo trees its diagnostics are
  -- mostly false positives (hundreds per model file).
  handlers = {
    ["textDocument/publishDiagnostics"] = function(err, result, ctx)
      if odoo_root(vim.uri_to_fname(result.uri)) then
        result.diagnostics = {}
      end
      vim.lsp.diagnostic.on_publish_diagnostics(err, result, ctx)
    end,
  },
})

lsp.setup()

-- odoo-ls: Odoo-aware server for Python, XML/OWL templates and JS (models,
-- fields, env['...'], XML ids, components <-> templates).
-- It isn't an lspconfig server, so lsp-zero's on_attach and cmp capabilities
-- don't reach it; pass them here.
vim.lsp.config("odoo_ls", {
  -- The plugin only lists python/xml; the server also handles JS/TS (OWL
  -- components <-> templates, @web/... imports) and CSV data files.
  filetypes = {"python", "xml", "javascript", "typescript", "csv"},
  -- Only start inside an Odoo tree; other projects get pyright/ts_ls alone.
  root_dir = function(bufnr, on_dir)
    local root = odoo_root(bufnr)
    if root then on_dir(root) end
  end,
  -- odoo-neovim pins the workspace to nvim's cwd. Use the odools.toml dir
  -- instead, so community and enterprise are both in the workspace no matter
  -- where nvim was opened.
  before_init = function(params, config)
    params.workspaceFolders = {{uri = vim.uri_from_fname(config.root_dir), name = "main_folder"}}
  end,
  capabilities = require("cmp_nvim_lsp").default_capabilities(),
  on_attach = on_attach,
})
vim.lsp.enable("odoo_ls")

vim.diagnostic.config({
    virtual_text = true
})
