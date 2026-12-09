-- Options are automatically loaded before lazy.nvim startup.
require("config.remote_clipboard").setup()

-- Preserve existing preferences
vim.opt.relativenumber = false
vim.g.autoformat = false

-- Python LSP & linter (used by LazyVim lang.python extra)
vim.g.lazyvim_python_lsp = "basedpyright"
vim.g.lazyvim_python_ruff = "ruff"

-- UI & UX feel
vim.opt.scrolloff = 8
vim.opt.sidescrolloff = 8
vim.opt.wrap = false
vim.opt.cursorline = true
vim.opt.signcolumn = "yes"
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.undofile = true
vim.opt.confirm = true

-- Keep floating/popup transparency crisp with Omarchy themes
vim.opt.pumblend = 0
vim.opt.winblend = 0

-- Modern folding defaults (used by nvim-ufo)
vim.opt.foldcolumn = "0"
vim.opt.foldlevel = 99
vim.opt.foldlevelstart = 99
vim.opt.foldenable = true
