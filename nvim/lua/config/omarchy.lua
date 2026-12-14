local M = {}

--- Return the path to Omarchy's active Neovim theme file.
function M.theme_file()
	return vim.fn.expand("~/.local/state/omarchy/current/theme/neovim.lua")
end

--- Return true when Omarchy OS (or its active theme state) is present.
function M.is_installed()
	return (vim.env.OMARCHY_PATH ~= nil and vim.fn.isdirectory(vim.env.OMARCHY_PATH) == 1)
		or vim.fn.isdirectory("/usr/share/omarchy") == 1
		or vim.fn.executable("omarchy") == 1
		or vim.fn.filereadable(M.theme_file()) == 1
end

return M
