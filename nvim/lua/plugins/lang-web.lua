return {
	-- Treesitter parsers for Python, HTML, CSS, JS/TS, Lua, Docker, Git
	{
		"nvim-treesitter/nvim-treesitter",
		opts = function(_, opts)
			opts.ensure_installed = opts.ensure_installed or {}
			vim.list_extend(opts.ensure_installed, {
				"bash",
				"css",
				"dockerfile",
				"git_config",
				"git_rebase",
				"gitattributes",
				"gitcommit",
				"gitignore",
				"html",
				"javascript",
				"jsdoc",
				"json",
				"jsonc",
				"lua",
				"luadoc",
				"markdown",
				"markdown_inline",
				"python",
				"scss",
				"tsx",
				"typescript",
				"yaml",
			})
		end,
	},

	-- Ensure Mason installs LSPs, formatters, and linters for all target languages
	{
		"mason-org/mason.nvim",
		opts = function(_, opts)
			opts.ensure_installed = opts.ensure_installed or {}
			vim.list_extend(opts.ensure_installed, {
				-- Web (HTML, CSS, Emmet, JS/TS, Tailwind)
				"html-lsp",
				"css-lsp",
				"emmet-language-server",
				"tailwindcss-language-server",
				"prettier",
				"eslint-lsp",
				-- Python
				"basedpyright",
				"ruff",
				"debugpy",
				-- Lua
				"lua-language-server",
				"stylua",
				-- Docker & YAML
				"dockerfile-language-server",
				"docker-compose-language-service",
				"hadolint",
				"yaml-language-server",
			})
		end,
	},

	-- Configure HTML, CSS, Emmet, and Lua LSP servers
	{
		"neovim/nvim-lspconfig",
		opts = {
			servers = {
				html = {},
				cssls = {},
				emmet_language_server = {
					filetypes = {
						"css",
						"html",
						"javascript",
						"javascriptreact",
						"less",
						"sass",
						"scss",
						"typescriptreact",
					},
				},
				lua_ls = {
					settings = {
						Lua = {
							workspace = { checkThirdParty = false },
							codeLens = { enable = true },
							completion = { callSnippet = "Replace" },
							hint = { enable = true },
						},
					},
				},
			},
		},
	},

	-- Formatting via conform.nvim (triggered manually with <leader>cf or when autoformat is toggled on)
	{
		"stevearc/conform.nvim",
		opts = {
			formatters_by_ft = {
				python = { "ruff_organize_imports", "ruff_format" },
				lua = { "stylua" },
				html = { "prettier" },
				css = { "prettier" },
				scss = { "prettier" },
				javascript = { "prettier" },
				javascriptreact = { "prettier" },
				typescript = { "prettier" },
				typescriptreact = { "prettier" },
				json = { "prettier" },
				jsonc = { "prettier" },
				yaml = { "prettier" },
			},
		},
	},

	-- Auto-close and auto-rename HTML/JSX/TSX tags
	{
		"windwp/nvim-ts-autotag",
		event = "InsertEnter",
		opts = {},
	},

	-- Inline color swatches for CSS, HTML, JS, and Lua (follows any theme)
	{
		"brenoprata10/nvim-highlight-colors",
		event = { "BufReadPost", "BufNewFile" },
		opts = {
			render = "virtual",
			virtual_symbol = "■",
			virtual_symbol_prefix = " ",
			virtual_symbol_suffix = "",
			virtual_symbol_position = "inline",
			enable_hex = true,
			enable_short_hex = true,
			enable_rgb = true,
			enable_hsl = true,
			enable_var_usage = true,
			enable_named_colors = true,
			enable_tailwind = true,
		},
	},

	-- Inline npm package version hints in package.json
	{
		"vuki656/package-info.nvim",
		dependencies = { "MunifTanjim/nui.nvim" },
		event = "BufRead package.json",
		opts = {
			package_manager = "npm",
			hide_up_to_date = true,
		},
	},
}
