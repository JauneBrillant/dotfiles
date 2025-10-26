-- Basics
vim.opt.number = true
vim.opt.wrap = false

-- Indentations
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.softtabstop = 2
vim.opt.expandtab = true
vim.opt.smartindent = true
vim.opt.autoindent = true

-- Scroll
vim.opt.scrolloff = 10
vim.opt.sidescrolloff = 10

-- Clipboard
vim.opt.clipboard = "unnamedplus"

-- Appearance
vim.opt.winborder = "rounded"
vim.opt.signcolumn = "no"

-- Plugins
vim.pack.add({
  { src = "https://github.com/sainnhe/everforest" },
  { src = "https://github.com/neovim/nvim-lspconfig" }
})

-- Color Theme
vim.cmd("colorscheme everforest")
vim.cmd(":hi statusline guibg=NONE")

-- Lsp
local lspconfig = require("lspconfig")

-- Format On Save
vim.api.nvim_create_autocmd("BufWritePre", {
  callback = function(args)
    vim.lsp.buf.format({ bufnr = args.buf, async = false })
  end,
})

-- Diagnostic
vim.diagnostic.config({
  virtual_lines = true
})

-- Lua
lspconfig.lua_ls.setup({
  settings = {
    Lua = {
      diagnostics = {
        globals = { "vim" }
      }
    }
  }
})

-- Rust
lspconfig.rust_analyzer.setup({
  settings = {
    ["rust-analyzer"] = {
      check = {
        command = "clippy"
      }
    }
  }
})

-- Auto Reload when neovim config change
vim.cmd([[
  augroup MyAutoSource
    autocmd!
    autocmd BufWritePost init.lua source $MYVIMRC
  augroup END
]])
