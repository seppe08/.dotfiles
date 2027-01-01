-- Set <space> as the leader key before loading plugins
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Set to true if you use a Nerd Font in your terminal
vim.g.have_nerd_font = true

-- Load core settings
require("config.options")
require("config.keymaps")
require("config.autocmds")

-- Bootstrap and load lazy.nvim
require("config.lazy")
