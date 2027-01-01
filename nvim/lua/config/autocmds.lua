local augroup = vim.api.nvim_create_augroup
local autocmd = vim.api.nvim_create_autocmd

-- Highlight on yank
autocmd("TextYankPost", {
  group = augroup("highlight_yank", { clear = true }),
  callback = function()
    vim.hl.on_yank({ timeout = 180 })
  end,
})

-- Resize splits evenly when terminal window is resized
autocmd("VimResized", {
  group = augroup("resize_splits", { clear = true }),
  callback = function()
    local current_tab = vim.fn.tabpagenr()
    vim.cmd("tabdo wincmd =")
    vim.cmd("tabnext " .. current_tab)
  end,
})

-- Close helper windows with 'q'
autocmd("FileType", {
  group = augroup("close_with_q", { clear = true }),
  pattern = { "help", "qf", "lspinfo", "checkhealth", "man", "notify" },
  callback = function(event)
    vim.bo[event.buf].buflisted = false
    vim.keymap.set("n", "q", "<cmd>close<CR>", { buffer = event.buf, silent = true })
  end,
})

-- Use 4-space indentation for Python & Go tabs
autocmd("FileType", {
  group = augroup("lang_indent", { clear = true }),
  pattern = { "python" },
  callback = function()
    vim.opt_local.shiftwidth = 4
    vim.opt_local.tabstop = 4
    vim.opt_local.softtabstop = 4
  end,
})

autocmd("FileType", {
  group = augroup("go_indent", { clear = true }),
  pattern = { "go" },
  callback = function()
    vim.opt_local.expandtab = false
    vim.opt_local.shiftwidth = 4
    vim.opt_local.tabstop = 4
  end,
})

-- Force transparency across every popup, message, floating window, and plugin UI
local function apply_full_transparency()
  local groups = {
    -- Core editor windows & UI
    "Normal",
    "NormalNC",
    "NormalSB",
    "SignColumn",
    "LineNr",
    "LineNrAbove",
    "LineNrBelow",
    "CursorLineNr",
    "FoldColumn",
    "EndOfBuffer",
    "WinSeparator",
    "VertSplit",
    "StatusLine",
    "StatusLineNC",
    "TabLine",
    "TabLineFill",
    "TabLineSel",
    "WinBar",
    "WinBarNC",

    -- Floating windows & borders
    "NormalFloat",
    "FloatBorder",
    "FloatTitle",
    "FloatFooter",

    -- Messages & command line popups
    "MsgArea",
    "MsgSeparator",
    "ModeMsg",
    "MoreMsg",
    "Question",
    "ErrorMsg",
    "WarningMsg",

    -- Built-in completion / popup menu
    "Pmenu",
    "PmenuKind",
    "PmenuExtra",
    "PmenuSbar",
    "PmenuThumb",

    -- Diagnostics floating/virtual bg
    "DiagnosticVirtualTextError",
    "DiagnosticVirtualTextWarn",
    "DiagnosticVirtualTextInfo",
    "DiagnosticVirtualTextHint",
    "DiagnosticFloatingError",
    "DiagnosticFloatingWarn",
    "DiagnosticFloatingInfo",
    "DiagnosticFloatingHint",

    -- Which-key
    "WhichKey",
    "WhichKeyNormal",
    "WhichKeyFloat",
    "WhichKeyBorder",
    "WhichKeyTitle",

    -- blink.cmp
    "BlinkCmpMenu",
    "BlinkCmpMenuBorder",
    "BlinkCmpDoc",
    "BlinkCmpDocBorder",
    "BlinkCmpDocSeparator",
    "BlinkCmpSignatureHelp",
    "BlinkCmpSignatureHelpBorder",

    -- snacks.nvim (picker, explorer, notifier, dashboard, terminal, input)
    "SnacksNormal",
    "SnacksNormalNC",
    "SnacksWinBar",
    "SnacksWinBarNC",
    "SnacksBackdrop",
    "SnacksPicker",
    "SnacksPickerNormal",
    "SnacksPickerBorder",
    "SnacksPickerTitle",
    "SnacksPickerInput",
    "SnacksPickerInputBorder",
    "SnacksPickerInputTitle",
    "SnacksPickerList",
    "SnacksPickerListBorder",
    "SnacksPickerListTitle",
    "SnacksPickerPreview",
    "SnacksPickerPreviewBorder",
    "SnacksPickerPreviewTitle",
    "SnacksExplorerNormal",
    "SnacksNotifierInfo",
    "SnacksNotifierWarn",
    "SnacksNotifierError",
    "SnacksNotifierDebug",
    "SnacksNotifierTrace",
    "SnacksNotifierBorderInfo",
    "SnacksNotifierBorderWarn",
    "SnacksNotifierBorderError",
    "SnacksNotifierBorderDebug",
    "SnacksNotifierBorderTrace",
    "SnacksNotifierTitleInfo",
    "SnacksNotifierTitleWarn",
    "SnacksNotifierTitleError",
    "SnacksNotifierTitleDebug",
    "SnacksNotifierTitleTrace",
    "SnacksNotifierFooterInfo",
    "SnacksNotifierFooterWarn",
    "SnacksNotifierFooterError",
    "SnacksNotifierFooterDebug",
    "SnacksNotifierFooterTrace",
    "SnacksDashboardNormal",
    "SnacksDashboardHeader",
    "SnacksInputNormal",
    "SnacksInputBorder",
    "SnacksInputTitle",
    "SnacksTerminalNormal",
    "SnacksTerminalBorder",

    -- lazy.nvim & mason.nvim
    "LazyNormal",
    "MasonNormal",

    -- mini.statusline & icons
    "MiniStatuslineInactive",
    "MiniStatuslineFilename",
    "MiniStatuslineDevinfo",
    "MiniStatuslineFileinfo",
  }

  for _, name in ipairs(groups) do
    local ok, hl = pcall(vim.api.nvim_get_hl, 0, { name = name, link = false })
    if ok and type(hl) == "table" then
      hl.bg = nil
      hl.ctermbg = nil
      vim.api.nvim_set_hl(0, name, hl)
    else
      vim.api.nvim_set_hl(0, name, { bg = "NONE", ctermbg = "NONE" })
    end
  end
end

autocmd("ColorScheme", {
  group = augroup("full_transparency", { clear = true }),
  callback = apply_full_transparency,
})

-- Re-apply after Lazy loads UI plugins that define highlight groups lazily
autocmd("User", {
  group = augroup("full_transparency_lazy", { clear = true }),
  pattern = "VeryLazy",
  callback = apply_full_transparency,
})
