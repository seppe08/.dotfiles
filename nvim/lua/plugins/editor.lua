return {
  -- Treesitter for accurate syntax highlighting & indentation
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    event = { "BufReadPost", "BufNewFile" },
    cmd = { "TSUpdate", "TSInstall" },
    config = function()
      local ensure_installed = {
        "python",
        "typescript",
        "tsx",
        "javascript",
        "jsdoc",
        "go",
        "gomod",
        "gosum",
        "gowork",
        "html",
        "css",
        "lua",
        "luadoc",
        "dockerfile",
        "yaml",
        "json",
        "bash",
        "markdown",
        "markdown_inline",
        "vim",
        "vimdoc",
        "regex",
      }

      local ok, ts = pcall(require, "nvim-treesitter")
      if ok and ts.setup then
        -- nvim-treesitter (main branch / v1.x)
        ts.setup()
        local installed = ts.get_installed and ts.get_installed() or {}
        local missing = vim.tbl_filter(function(lang)
          return not vim.tbl_contains(installed, lang)
        end, ensure_installed)
        if #missing > 0 then
          ts.install(missing)
        end

        vim.api.nvim_create_autocmd("FileType", {
          group = vim.api.nvim_create_augroup("treesitter_start", { clear = true }),
          callback = function(event)
            local lang = vim.treesitter.language.get_lang(event.match) or event.match
            if pcall(vim.treesitter.language.add, lang) then
              pcall(vim.treesitter.start, event.buf, lang)
              vim.bo[event.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
            end
          end,
        })
      else
        -- Fallback for older nvim-treesitter (master branch)
        require("nvim-treesitter.configs").setup({
          ensure_installed = ensure_installed,
          auto_install = true,
          highlight = { enable = true },
          indent = { enable = true },
        })
      end
    end,
  },

  -- Git signs & hunk actions
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      signs = {
        add = { text = "▎" },
        change = { text = "▎" },
        delete = { text = "" },
        topdelete = { text = "" },
        changedelete = { text = "▎" },
      },
      on_attach = function(bufnr)
        local gs = package.loaded.gitsigns
        local map = function(mode, lhs, rhs, desc)
          vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
        end
        map("n", "]h", gs.next_hunk, "Next Git Hunk")
        map("n", "[h", gs.prev_hunk, "Previous Git Hunk")
        map("n", "<leader>gs", gs.stage_hunk, "Stage Hunk")
        map("n", "<leader>gr", gs.reset_hunk, "Reset Hunk")
        map("n", "<leader>gp", gs.preview_hunk, "Preview Hunk")
        map("n", "<leader>gb", gs.blame_line, "Blame Line")
        map("n", "<leader>gd", gs.diffthis, "Diff This")
      end,
    },
  },

  -- Lightweight editing helpers (pairs, surround, textobjects)
  {
    "echasnovski/mini.pairs",
    event = "InsertEnter",
    opts = {},
  },
  {
    "echasnovski/mini.surround",
    event = { "BufReadPost", "BufNewFile" },
    opts = {},
  },
  {
    "echasnovski/mini.ai",
    event = { "BufReadPost", "BufNewFile" },
    opts = { n_lines = 500 },
  },
}
