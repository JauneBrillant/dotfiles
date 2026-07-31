local M = {}

local function format_lua(bufnr)
	local filename = vim.api.nvim_buf_get_name(bufnr)
	local old_lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
	local content = table.concat(old_lines, "\n") .. "\n"
	local result = vim.system({ "stylua", "--stdin-filepath", filename, "-" }, { stdin = content, text = true }):wait()
	if result.code ~= 0 then
		vim.notify("stylua failed:\n" .. (result.stderr or ""), vim.log.levels.ERROR)
		return
	end
	local new_lines = vim.split(result.stdout, "\n")
	if new_lines[#new_lines] == "" then
		table.remove(new_lines)
	end
	if not vim.deep_equal(old_lines, new_lines) then
		vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, new_lines)
	end
end

function M.setup()
	local group = vim.api.nvim_create_augroup("MyLspFormat", { clear = true })
	vim.api.nvim_create_autocmd("BufWritePre", {
		group = group,
		callback = function(args)
			if vim.bo[args.buf].filetype == "lua" then
				format_lua(args.buf)
			else
				vim.lsp.buf.format({ bufnr = args.buf, async = false })
			end
		end,
	})
end

return M
