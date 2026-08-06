-- Options
vim.g.mapleader = " "
vim.opt.termguicolors = true
vim.opt.mouse = ""
vim.opt.number = false
vim.opt.wrap = false
vim.opt.linebreak = true
vim.opt.laststatus = 3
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
	{ src = "https://github.com/rose-pine/neovim", name = "rose-pine" },
	{ src = "https://github.com/neovim/nvim-lspconfig" },
	{ src = "https://github.com/nvim-treesitter/nvim-treesitter" },
	{ src = "https://github.com/stevearc/oil.nvim" },
	{ src = "https://github.com/lewis6991/gitsigns.nvim" },
	{ src = "https://github.com/malewicz1337/oil-git.nvim", name = "oil-git-malewicz.nvim" },
})

-- Core UI2
require("vim._core.ui2").enable({})

-- Color
-- rose-pine は main / moon（dark 系）と dawn（light）の 3 variant。
-- variant 名まで指定すると background に依存せず決まる。
-- wezterm.lua の color_scheme と対になっている
vim.cmd("colorscheme rose-pine-dawn")

-- Custom Gutter
vim.opt.statuscolumn = "%!v:lua.require'statuscolumn'.render()"

-- Statusline
-- 右下にファイル名だけを出す。背景は本文と同じにして、線を目立たせない。
local function style_statusline()
	local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
	local comment = vim.api.nvim_get_hl(0, { name = "Comment", link = false })
	vim.api.nvim_set_hl(0, "StatusLine", { bg = normal.bg, fg = comment.fg })
end
vim.api.nvim_create_autocmd("ColorScheme", { callback = style_statusline })
style_statusline() -- colorscheme は既に適用済みなので、初回はここで当てる

-- %= で右寄せ、%f が編集中のファイルパス、%m が [+] などの変更マーク
vim.opt.statusline = "%=%f%m "

-- Git Sign
require("gitsigns").setup()

-- Oil
require("oil").setup()
require("oil-git").setup()
vim.keymap.set("n", "-", "<CMD>Oil<CR>", { desc = "Open parent directory" })

-- oil-git の既定色は Catppuccin 決め打ちで、カラースキームに追従しない。
-- gitsigns と同じ Added / Changed / Removed に link して揃える。
-- colorscheme を実行すると highlight clear されるので、ColorScheme のたびに貼り直す
local oil_git_links = {
	OilGitAdded = "Added",
	OilGitModified = "Changed",
	OilGitModifiedStaged = "Added", -- git status と同じく、staged 側を Added の色に
	OilGitModifiedUnstaged = "Changed",
	OilGitDeleted = "Removed",
	OilGitRenamed = "Special",
	OilGitCopied = "Special",
	OilGitConflict = "Error",
	OilGitUntracked = "Constant",
	OilGitIgnored = "Comment",
	OilGitBranch = "Title",
}
local function style_oil_git()
	for name, target in pairs(oil_git_links) do
		vim.api.nvim_set_hl(0, name, { link = target })
	end
end
vim.api.nvim_create_autocmd("ColorScheme", { callback = style_oil_git })
style_oil_git() -- colorscheme は既に適用済みなので、初回はここで当てる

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

		-- 引数名などをゴーストテキストで表示。<leader>h でトグル
		if client and client:supports_method("textDocument/inlayHint") then
			vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
			vim.keymap.set("n", "<leader>h", function()
				vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr }), { bufnr = bufnr })
			end, { buffer = bufnr, desc = "Toggle inlay hints" })
		end

		-- 入力中に関数シグネチャをポップアップ表示
		if client and client:supports_method("textDocument/signatureHelp") then
			vim.keymap.set(
				{ "n", "i" },
				"<C-s>",
				vim.lsp.buf.signature_help,
				{ buffer = bufnr, desc = "Signature help" }
			)
		end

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
