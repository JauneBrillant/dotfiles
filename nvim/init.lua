-- Options
vim.g.mapleader = " "
vim.o.mouse = ""
vim.o.wrap = false
vim.o.fillchars = "eob: "
vim.o.swapfile = false
vim.o.clipboard = "unnamedplus"

vim.o.number = true
vim.o.signcolumn = "no"
vim.o.statuscolumn = "%=%l  "
vim.o.laststatus = 3
vim.o.cmdheight = 0

vim.o.expandtab = true
vim.o.shiftwidth = 4
vim.o.tabstop = 4
vim.o.softtabstop = 4

vim.o.scrolloff = 999
vim.o.sidescrolloff = 999

vim.o.autocomplete = true
vim.opt.complete:append("o")
vim.o.completeopt = "menuone,popup,noselect"
vim.o.pumheight = 5
vim.o.pummaxwidth = 30

vim.keymap.set("i", "<Tab>", function()
    if vim.fn.pumvisible() == 0 then
        return "<Tab>"
    end
    -- nothing highlighted yet (default with noselect) -> select first match, then confirm
    return vim.fn.complete_info({ "selected" }).selected == -1 and "<C-n><C-y>" or "<C-y>"
end, { expr = true, silent = true, desc = "Confirm completion" })

-- Plugins
vim.pack.add({
    { src = "https://github.com/everviolet/nvim",                name = "evergarden" },
    { src = "https://github.com/neovim/nvim-lspconfig" },
    { src = "https://github.com/nvim-treesitter/nvim-treesitter" },
    { src = "https://github.com/stevearc/oil.nvim" },
    { src = "https://github.com/echasnovski/mini.diff" },
})

-- Core UI2
require("vim._core.ui2").enable({})

-- Color
require("evergarden").setup({
    theme = { variant = "fall" },
    editor = { transparent_background = true },
})
vim.cmd("colorscheme evergarden")

-- Git Sign
require("mini.diff").setup()
vim.keymap.set("n", "<leader>s", function()
    require("mini.diff").toggle(0)
end, { desc = "Toggle diff highlight" })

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
        vim.lsp.completion.enable(true, args.data.client_id, args.buf)
        vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = args.buf, desc = "Go to definition" })
        vim.keymap.set("n", "<leader>h", function()
            vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = args.buf }), { bufnr = args.buf })
        end, { buffer = args.buf, desc = "Toggle inlay hints" })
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

-- IME: drop back to ASCII whenever nvim takes focus (Carbon TIS via LuaJIT FFI)
-- local ok, carbon = pcall(function()
--     local ffi = require("ffi")
--     pcall(ffi.cdef, [[
--         typedef void* TISInputSourceRef;
--         TISInputSourceRef TISCopyCurrentASCIICapableKeyboardInputSource(void);
--         int TISSelectInputSource(TISInputSourceRef);
--         void CFRelease(void*);
--     ]])
--     return ffi.load("/System/Library/Frameworks/Carbon.framework/Carbon")
-- end)
-- if ok then
--     vim.api.nvim_create_autocmd({ "FocusGained", "InsertLeave" }, {
--         group = vim.api.nvim_create_augroup("MyIme", { clear = true }),
--         callback = function()
--             local src = carbon.TISCopyCurrentASCIICapableKeyboardInputSource()
--             if src ~= nil then
--                 carbon.TISSelectInputSource(src)
--                 carbon.CFRelease(src)
--             end
--         end,
--     })
-- end
