local M = {}

local diag_sign_text = {
	[vim.diagnostic.severity.ERROR] = "✗",
	[vim.diagnostic.severity.WARN] = "⚠",
	[vim.diagnostic.severity.INFO] = "ℹ",
	[vim.diagnostic.severity.HINT] = "•",
}
local diag_sign_hl = {
	[vim.diagnostic.severity.ERROR] = "DiagnosticSignError",
	[vim.diagnostic.severity.WARN] = "DiagnosticSignWarn",
	[vim.diagnostic.severity.INFO] = "DiagnosticSignInfo",
	[vim.diagnostic.severity.HINT] = "DiagnosticSignHint",
}

function M.render()
	local bufnr = vim.api.nvim_get_current_buf()
	local lnum0 = vim.v.lnum - 1

	local diag_col = "  "
	local diags = vim.diagnostic.get(bufnr, { lnum = lnum0 })
	if #diags > 0 then
		table.sort(diags, function(a, b)
			return a.severity < b.severity
		end)
		local sev = diags[1].severity
		diag_col = "%#" .. diag_sign_hl[sev] .. "#" .. diag_sign_text[sev] .. " %*"
	end

	local git_col = "  "
	local ns = vim.api.nvim_get_namespaces()["gitsigns_signs_"]
	if ns then
		local marks = vim.api.nvim_buf_get_extmarks(bufnr, ns, { lnum0, 0 }, { lnum0, -1 }, { details = true })
		if #marks > 0 and marks[1][4].sign_text then
			local d = marks[1][4]
			git_col = "%#" .. d.sign_hl_group .. "#" .. (d.sign_text:gsub("%s+$", "")) .. " %*"
		end
	end

	return git_col .. diag_col
end

return M
