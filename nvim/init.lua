-- Options
vim.g.mapleader = " "
vim.opt.termguicolors = true
vim.opt.mouse = ""
vim.opt.number = false
vim.opt.wrap = false
vim.opt.linebreak = true
vim.opt.laststatus = 0
vim.opt.cmdheight = 0
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4
vim.opt.expandtab = true
vim.opt.scrolloff = 10
vim.opt.sidescrolloff = 10
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.swapfile = false
vim.opt.confirm = true
vim.opt.completeopt = "menu,menuone,noinsert,fuzzy,popup"
vim.opt.clipboard = "unnamedplus"
vim.opt.wildoptions:append({ "fuzzy" })
vim.opt.nrformats:append({ "blank", "alpha" })
vim.opt.path:append({ "**" })

-- Plugins
vim.pack.add({
	{ src = "https://github.com/sainnhe/everforest" },
	{ src = "https://github.com/neovim/nvim-lspconfig" },
	{ src = "https://github.com/nvim-treesitter/nvim-treesitter" },
	{ src = "https://github.com/stevearc/oil.nvim" },
	{ src = "https://github.com/lewis6991/gitsigns.nvim" },
	{ src = "https://github.com/malewicz1337/oil-git.nvim", name = "oil-git-malewicz.nvim" },
})

-- Core UI2
require("vim._core.ui2").enable({})

-- Color
vim.cmd("colorscheme everforest")

-- Custom Gutter
vim.opt.statuscolumn = "%!v:lua.require'statuscolumn'.render()"

-- Git Sign
require("gitsigns").setup()

-- Oil
require("oil").setup()
require("oil-git").setup()
vim.keymap.set("n", "-", "<CMD>Oil<CR>", { desc = "Open parent directory" })

-- Treesitter
local treesitter_langs = { "zig", "rust", "c", "typescript", "lua" }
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
vim.lsp.config("lua_ls", {
	settings = {
		Lua = {
			diagnostics = {
				globals = { "vim" },
			},
		},
	},
})

vim.lsp.config("rust_analyzer", {
	settings = {
		["rust-analyzer"] = {
			check = {
				command = "clippy",
			},
		},
	},
})

vim.lsp.enable({ "lua_ls", "rust_analyzer", "zls" })

vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(args)
		local bufnr = args.buf
		local client = vim.lsp.get_client_by_id(args.data.client_id)
		vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = bufnr, desc = "Go to definition" })
		vim.keymap.set("n", "gD", vim.lsp.buf.declaration, { buffer = bufnr, desc = "Go to declaration" })

		if client and client:supports_method("textDocument/completion") then
			vim.lsp.completion.enable(true, client.id, bufnr, { autotrigger = true })
			vim.api.nvim_create_autocmd("InsertCharPre", {
				buffer = bufnr,
				callback = function()
					if vim.fn.pumvisible() == 0 and vim.v.char:match("[%w_]") then
						vim.schedule(function()
							vim.lsp.completion.get()
						end)
					end
				end,
			})
		end
	end,
})

vim.diagnostic.config({
	underline = true,
	virtual_text = {
		spacing = 4,
		prefix = "●",
		source = "if_many",
	},
	signs = false, -- rendered manually by the custom statuscolumn instead
	severity_sort = true,
	float = {
		border = "rounded",
		header = "",
		prefix = "",
		source = "if_many",
	},
})

require("format_on_save").setup()
