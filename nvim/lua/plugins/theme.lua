local omarchy = require("config.omarchy")
if omarchy.is_installed() then
	local theme_file = omarchy.theme_file()
	if vim.fn.filereadable(theme_file) == 1 then
		return dofile(theme_file)
	end
end
return {}
