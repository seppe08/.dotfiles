local opt = vim.opt

-- Line numbers
opt.number = true
opt.relativenumber = true

-- Tabs & indentation
opt.tabstop = 2
opt.shiftwidth = 2
opt.softtabstop = 2
opt.expandtab = true
opt.smartindent = true

-- Cursor
opt.guicursor = ""

-- Wrapping & scrolling
opt.wrap = false
opt.scrolloff = 8
opt.sidescrolloff = 8

-- Search
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = true
opt.incsearch = true

-- UI & appearance
opt.termguicolors = true
opt.signcolumn = "yes"
opt.cursorline = true
opt.winborder = "rounded"
opt.laststatus = 3 -- global statusline
opt.showmode = false -- shown in statusline
opt.pumheight = 10
opt.pumblend = 0 -- keep full terminal transparency (no fake blending)
opt.winblend = 0

-- Splits
opt.splitright = true
opt.splitbelow = true

-- Files, undo & swap
opt.undofile = true
opt.swapfile = false
opt.backup = false
opt.confirm = true

-- Timing
opt.updatetime = 250
opt.timeoutlen = 300

-- Clipboard (sync with system clipboard asynchronously)
vim.schedule(function()
	opt.clipboard = "unnamedplus"
end)

-- Completion behavior
opt.completeopt = { "menu", "menuone", "noselect" }

-- Subtle whitespace markers
opt.list = true
opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

-- Live substitution preview in split
opt.inccommand = "split"

-- Better folding defaults (Treesitter-friendly)
opt.foldlevel = 99
opt.foldlevelstart = 99
opt.foldenable = true

-- Shorten messages
opt.shortmess:append("cI")
