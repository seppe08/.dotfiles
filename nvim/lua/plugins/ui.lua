return {
	-- Rounded borders for LSP hover & signature popups
	{
		"folke/noice.nvim",
		opts = {
			presets = {
				bottom_search = true,
				command_palette = true,
				long_message_to_split = true,
				lsp_doc_border = true,
			},
		},
	},

	-- Rounded borders on completion & documentation popups
	{
		"saghen/blink.cmp",
		opts = {
			completion = {
				menu = {
					border = "rounded",
					winhighlight = "Normal:NormalFloat,FloatBorder:FloatBorder,CursorLine:PmenuSel,Search:None",
				},
				documentation = {
					auto_show = true,
					auto_show_delay_ms = 200,
					window = {
						border = "rounded",
						winhighlight = "Normal:NormalFloat,FloatBorder:FloatBorder,Search:None",
					},
				},
			},
			signature = {
				enabled = true,
				window = {
					border = "rounded",
					winhighlight = "Normal:NormalFloat,FloatBorder:FloatBorder,Search:None",
				},
			},
		},
	},

	-- Rounded diagnostic floats & crisp virtual text
	{
		"neovim/nvim-lspconfig",
		opts = {
			diagnostics = {
				underline = true,
				update_in_insert = false,
				virtual_text = {
					spacing = 4,
					source = "if_many",
					prefix = "●",
				},
				severity_sort = true,
				float = {
					border = "rounded",
					source = true,
				},
			},
		},
	},

	-- Rounded border for which-key popup
	{
		"folke/which-key.nvim",
		opts = {
			win = {
				border = "rounded",
			},
		},
	},

	-- Subtle indent guides, scope highlighting, and word references (uses active theme highlights)
	{
		"folke/snacks.nvim",
		opts = {
			indent = { enabled = true },
			scope = { enabled = true },
			words = { enabled = true },
			notifier = {
				enabled = true,
				timeout = 3000,
			},
		},
	},

	-- Clean pill/line separators for lualine (theme transparency stays managed by lualine-transparent.lua)
	{
		"nvim-lualine/lualine.nvim",
		opts = function(_, opts)
			opts.options = opts.options or {}
			opts.options.component_separators = { left = "│", right = "│" }
			opts.options.section_separators = { left = "", right = "" }
		end,
	},

	-- Modern Treesitter/indent folding with fold-line counts and preview
	{
		"kevinhwang91/nvim-ufo",
		dependencies = { "kevinhwang91/promise-async" },
		event = "BufReadPost",
		keys = {
			{
				"zR",
				function()
					require("ufo").openAllFolds()
				end,
				desc = "Open all folds",
			},
			{
				"zM",
				function()
					require("ufo").closeAllFolds()
				end,
				desc = "Close all folds",
			},
			{
				"zp",
				function()
					require("ufo").peekFoldedLinesUnderCursor()
				end,
				desc = "Peek fold",
			},
		},
		opts = {
			provider_selector = function()
				return { "treesitter", "indent" }
			end,
		},
	},
}
