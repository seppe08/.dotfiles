return {
  -- Colorscheme: Rose Pine (default dark + full transparency)
  {
    "rose-pine/neovim",
    name = "rose-pine",
    lazy = false,
    priority = 1000,
    config = function()
      require("rose-pine").setup({
        variant = "main", -- default dark
        dark_variant = "main",
        dim_inactive_windows = false,
        extend_background_behind_borders = true,
        styles = {
          bold = true,
          italic = true,
          transparency = true,
        },
        highlight_groups = {
          Normal = { bg = "NONE" },
          NormalNC = { bg = "NONE" },
          NormalFloat = { bg = "NONE" },
          FloatBorder = { bg = "NONE" },
          FloatTitle = { bg = "NONE" },
          Pmenu = { bg = "NONE" },
          PmenuSbar = { bg = "NONE" },
          StatusLine = { bg = "NONE" },
          StatusLineNC = { bg = "NONE" },
          MsgArea = { bg = "NONE" },
          WinSeparator = { fg = "highlight_med", bg = "NONE" },
          CursorLine = { bg = "highlight_low", blend = 35 },
          Visual = { bg = "highlight_med", blend = 45 },
          PmenuSel = { bg = "highlight_med", bold = true },
          BlinkCmpMenuSelection = { bg = "highlight_med", bold = true },
        },
      })
      vim.cmd.colorscheme("rose-pine")
    end,
  },

  -- Lightweight IDE suite: explorer, picker, notifier, terminal, dashboard, lazygit
  {
    "folke/snacks.nvim",
    priority = 900,
    lazy = false,
    opts = {
      bigfile = { enabled = true },
      dashboard = { enabled = true },
      explorer = { enabled = true },
      indent = { enabled = true },
      input = { enabled = true },
      notifier = {
        enabled = true,
        timeout = 3000,
        style = "compact",
      },
      picker = {
        enabled = true,
        ui_select = true,
        win = {
          input = { wo = { winblend = 0 } },
          list = { wo = { winblend = 0 } },
          preview = { wo = { winblend = 0 } },
        },
      },
      quickfile = { enabled = true },
      scroll = { enabled = false },
      statuscolumn = { enabled = true },
      terminal = {
        enabled = true,
        win = { wo = { winblend = 0 } },
      },
      words = { enabled = true },
    },
    keys = {
      -- File explorer & pickers
      { "<leader>e", function() Snacks.explorer() end, desc = "File Explorer" },
      { "<leader><space>", function() Snacks.picker.smart() end, desc = "Smart Find Files" },
      { "<leader>ff", function() Snacks.picker.files() end, desc = "Find Files" },
      { "<leader>fg", function() Snacks.picker.grep() end, desc = "Live Grep" },
      { "<leader>fw", function() Snacks.picker.grep_word() end, mode = { "n", "x" }, desc = "Grep Word/Selection" },
      { "<leader>fb", function() Snacks.picker.buffers() end, desc = "Buffers" },
      { "<leader>fr", function() Snacks.picker.recent() end, desc = "Recent Files" },
      { "<leader>fh", function() Snacks.picker.help() end, desc = "Help Pages" },
      { "<leader>fk", function() Snacks.picker.keymaps() end, desc = "Keymaps" },
      { "<leader>fd", function() Snacks.picker.diagnostics() end, desc = "Diagnostics" },
      { "<leader>fs", function() Snacks.picker.lsp_symbols() end, desc = "LSP Symbols" },
      { "<leader>n", function() Snacks.picker.notifications() end, desc = "Notification History" },

      -- Buffers, terminal & git
      { "<leader>bd", function() Snacks.bufdelete() end, desc = "Delete Buffer" },
      { "<leader>gg", function() Snacks.lazygit() end, desc = "Lazygit" },
      { "<c-/>", function() Snacks.terminal() end, mode = { "n", "t" }, desc = "Toggle Terminal" },
      { "<leader>t", function() Snacks.terminal() end, desc = "Toggle Terminal" },
    },
  },

  -- Icons
  {
    "echasnovski/mini.icons",
    lazy = true,
    opts = {},
    init = function()
      package.preload["nvim-web-devicons"] = function()
        require("mini.icons").mock_nvim_web_devicons()
        return package.loaded["nvim-web-devicons"]
      end
    end,
  },

  -- Minimal statusline
  {
    "echasnovski/mini.statusline",
    event = "VeryLazy",
    opts = {
      use_icons = vim.g.have_nerd_font,
    },
  },

  -- Keybind hints popup
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      preset = "helix",
      win = {
        border = "rounded",
        wo = { winblend = 0 },
      },
      spec = {
        { "<leader>b", group = "Buffer" },
        { "<leader>c", group = "Code / LSP" },
        { "<leader>f", group = "Find" },
        { "<leader>g", group = "Git" },
        { "<leader>q", group = "Quit / Diagnostics" },
        { "<leader>s", group = "Split" },
      },
    },
  },
}
