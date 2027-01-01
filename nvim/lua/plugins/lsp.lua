-- Detect Python virtual environment even when not activated in the shell
local function find_python_path(workspace)
  -- 1. Already activated virtualenv
  if vim.env.VIRTUAL_ENV and vim.env.VIRTUAL_ENV ~= "" then
    local py = vim.env.VIRTUAL_ENV .. "/bin/python"
    if vim.fn.executable(py) == 1 then
      return py
    end
  end

  -- 2. Local project venv folders (walks upward for nested files/monorepos)
  local start = workspace or vim.fn.getcwd()
  local found = vim.fs.find({ ".venv", "venv", "env", ".env" }, {
    path = start,
    upward = true,
    type = "directory",
    limit = math.huge,
  })
  for _, dir in ipairs(found) do
    local py = dir .. "/bin/python"
    if vim.fn.executable(py) == 1 then
      return py
    end
  end

  -- 3. Active Conda environment
  if vim.env.CONDA_PREFIX and vim.env.CONDA_PREFIX ~= "" then
    local py = vim.env.CONDA_PREFIX .. "/bin/python"
    if vim.fn.executable(py) == 1 then
      return py
    end
  end

  -- 4. System Python fallback
  local sys_py = vim.fn.exepath("python3")
  return sys_py ~= "" and sys_py or "python"
end

local servers = {
  pyrefly = {
    before_init = function(_, config)
      local root = config.root_dir or vim.fn.getcwd()
      local py = find_python_path(root)
      config.settings = config.settings or {}
      config.settings.python = config.settings.python or {}
      config.settings.python.pythonPath = py
    end,
    settings = {
      python = {
        pyrefly = {
          displayTypeErrors = "force-on",
        },
      },
    },
  },
  ts_ls = {},
  gopls = {
    settings = {
      gopls = {
        analyses = {
          unusedparams = true,
          shadow = true,
        },
        staticcheck = true,
        gofumpt = true,
      },
    },
  },
  html = {},
  cssls = {},
  lua_ls = {
    settings = {
      Lua = {
        runtime = { version = "LuaJIT" },
        workspace = {
          checkThirdParty = false,
          library = {
            vim.env.VIMRUNTIME,
          },
        },
        diagnostics = {
          globals = { "vim", "Snacks" },
        },
        telemetry = { enable = false },
      },
    },
  },
  dockerls = {},
  docker_compose_language_service = {},
}

return {
  -- Mason package manager (auto-installs LSPs, formatters & linters)
  {
    "williamboman/mason.nvim",
    event = "VeryLazy",
    cmd = { "Mason", "MasonInstall", "MasonUpdate", "MasonUninstall" },
    opts = {
      ui = {
        border = "rounded",
      },
    },
  },

  {
    "williamboman/mason-lspconfig.nvim",
    event = "VeryLazy",
    dependencies = { "williamboman/mason.nvim" },
    opts = {
      ensure_installed = vim.tbl_keys(servers),
      automatic_enable = false, -- we configure & enable cleanly below
    },
  },

  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    event = "VeryLazy",
    cmd = { "MasonToolsInstall", "MasonToolsUpdate" },
    dependencies = { "williamboman/mason.nvim" },
    opts = {
      ensure_installed = {
        "ruff",      -- Python linter & formatter
        "prettier",  -- JS / TS / HTML / CSS / JSON / YAML formatter
        "goimports", -- Go imports formatter
        "stylua",    -- Lua formatter
      },
      auto_update = false,
      run_on_start = true,
      start_delay = 500,
    },
    config = function(_, opts)
      local mti = require("mason-tool-installer")
      mti.setup(opts)
      mti.run_on_start()
    end,
  },

  -- LSP Configuration (uses Neovim's native vim.lsp.config / vim.lsp.enable API)
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "williamboman/mason.nvim",
      "williamboman/mason-lspconfig.nvim",
      "saghen/blink.cmp",
    },
    config = function()
      local capabilities = require("blink.cmp").get_lsp_capabilities()

      -- Configure diagnostics appearance
      vim.diagnostic.config({
        severity_sort = true,
        float = { border = "rounded", source = "if_many" },
        underline = { severity = vim.diagnostic.severity.ERROR },
        virtual_text = {
          source = "if_many",
          spacing = 2,
        },
      })

      -- LSP keymaps attached per buffer
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("lsp_attach_keymaps", { clear = true }),
        callback = function(event)
          local map = function(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buffer = event.buf, desc = "LSP: " .. desc })
          end

          map("n", "gd", function() Snacks.picker.lsp_definitions() end, "Go to Definition")
          map("n", "gr", function() Snacks.picker.lsp_references() end, "References")
          map("n", "gI", function() Snacks.picker.lsp_implementations() end, "Implementations")
          map("n", "gy", function() Snacks.picker.lsp_type_definitions() end, "Type Definition")
          map("n", "gD", vim.lsp.buf.declaration, "Go to Declaration")
          map("n", "K", vim.lsp.buf.hover, "Hover Documentation")
          map("n", "<leader>cr", vim.lsp.buf.rename, "Rename Symbol")
          map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "Code Action")

          -- Toggle inlay hints if supported
          local client = vim.lsp.get_client_by_id(event.data.client_id)
          if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_inlayHint) then
            map("n", "<leader>ch", function()
              vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }))
            end, "Toggle Inlay Hints")
          end
        end,
      })

      -- Register and enable all configured servers via native vim.lsp API
      for name, cfg in pairs(servers) do
        cfg.capabilities = vim.tbl_deep_extend("force", {}, capabilities, cfg.capabilities or {})
        vim.lsp.config(name, cfg)
        vim.lsp.enable(name)
      end
    end,
  },

  -- Formatting on save
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    keys = {
      {
        "<leader>cf",
        function()
          require("conform").format({ async = true, lsp_format = "fallback" })
        end,
        mode = { "n", "v" },
        desc = "Format Buffer",
      },
    },
    opts = {
      formatters_by_ft = {
        python = { "ruff_organize_imports", "ruff_format" },
        javascript = { "prettier" },
        javascriptreact = { "prettier" },
        typescript = { "prettier" },
        typescriptreact = { "prettier" },
        html = { "prettier" },
        css = { "prettier" },
        scss = { "prettier" },
        json = { "prettier" },
        yaml = { "prettier" },
        markdown = { "prettier" },
        go = { "goimports", "gofmt" },
        lua = { "stylua" },
      },
      format_on_save = {
        timeout_ms = 500,
        lsp_format = "fallback",
      },
    },
  },

  -- Async linting for tools outside LSP
  {
    "mfussenegger/nvim-lint",
    event = { "BufReadPost", "BufNewFile", "BufWritePost" },
    config = function()
      local lint = require("lint")
      lint.linters_by_ft = {
        python = { "ruff" },
      }

      vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
        group = vim.api.nvim_create_augroup("nvim_lint", { clear = true }),
        callback = function()
          lint.try_lint()
        end,
      })
    end,
  },
}
