-- Options
vim.g.mapleader = " "
vim.o.mouse = ""
vim.o.wrap = false
vim.o.fillchars = "eob: "
vim.o.swapfile = false
vim.o.clipboard = "unnamedplus"

vim.o.signcolumn = "yes:2"
vim.o.laststatus = 0
vim.o.cmdheight = 0

vim.o.expandtab = true
vim.o.shiftwidth = 4
vim.o.tabstop = 4
vim.o.softtabstop = 4

vim.o.scrolloff = 10
vim.o.sidescrolloff = 10

-- Plugins
vim.pack.add({
    { src = "https://github.com/sainnhe/everforest" },
    { src = "https://github.com/neovim/nvim-lspconfig" },
    { src = "https://github.com/nvim-treesitter/nvim-treesitter" },
    { src = "https://github.com/stevearc/oil.nvim" },
    { src = "https://github.com/echasnovski/mini.diff" },
})

-- Core UI2
require("vim._core.ui2").enable({})

-- Color
vim.g.everforest_background = "medium"
vim.cmd("colorscheme everforest")

-- Git Sign
require("mini.diff").setup({
    view = {
        style = "sign",
        signs = { add = "┃", change = "┃", delete = "▁" },
    },
})

-- Oil
require("oil").setup()
vim.keymap.set("n", "-", "<CMD>Oil<CR>", { desc = "Open parent directory" })

-- Treesitter
local treesitter_langs = { "zig", "rust", "c", "typescript" }
require("nvim-treesitter").install(treesitter_langs)

local treesitter_group = vim.api.nvim_create_augroup("MyTreesitter", { clear = true })
vim.api.nvim_create_autocmd("FileType", {
    group = treesitter_group,
    pattern = treesitter_langs,
    callback = function()
        pcall(vim.treesitter.start)
        vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end,
})

-- LSP
vim.lsp.enable({ "lua_ls", "rust_analyzer", "zls" })
vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(args)
        vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = args.buf, desc = "Go to definition" })
    end,
})

-- Diagnostic
vim.diagnostic.config({
    virtual_text = {
        spacing = 4,
        prefix = function(_, i, total)
            return i == total and "▸" or ""
        end,
        source = "if_many",
    },
    signs = {
        text = {
            [vim.diagnostic.severity.ERROR] = "x",
            [vim.diagnostic.severity.WARN] = "!",
            [vim.diagnostic.severity.INFO] = "i",
            [vim.diagnostic.severity.HINT] = "*",
        },
    },
    severity_sort = true,
})

-- Format on save
vim.api.nvim_create_autocmd("BufWritePre", {
    group = vim.api.nvim_create_augroup("MyFormat", { clear = true }),
    callback = function(args)
        if vim.lsp.get_clients({ bufnr = args.buf, method = "textDocument/formatting" })[1] then
            vim.lsp.buf.format({ bufnr = args.buf, async = false })
        end
    end,
})
