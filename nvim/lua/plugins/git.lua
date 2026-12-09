return {
	-- Inline git blame & crisp gutter signs
	{
		"lewis6991/gitsigns.nvim",
		opts = {
			current_line_blame = true,
			current_line_blame_opts = {
				virt_text = true,
				virt_text_pos = "eol",
				delay = 400,
				ignore_whitespace = true,
			},
			current_line_blame_formatter = "  <author>, <author_time:%R> • <summary>",
			signs = {
				add = { text = "▎" },
				change = { text = "▎" },
				delete = { text = "" },
				topdelete = { text = "" },
				changedelete = { text = "▎" },
				untracked = { text = "▎" },
			},
		},
	},

	-- Side-by-side git diff and file history viewer
	{
		"sindrets/diffview.nvim",
		cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory" },
		keys = {
			{ "<leader>gd", "<cmd>DiffviewOpen<cr>", desc = "Git Diff View" },
			{ "<leader>gh", "<cmd>DiffviewFileHistory %<cr>", desc = "File Git History" },
			{ "<leader>gH", "<cmd>DiffviewFileHistory<cr>", desc = "Repo Git History" },
			{ "<leader>gq", "<cmd>DiffviewClose<cr>", desc = "Close Diff View" },
		},
		opts = {
			enhanced_diff_hl = true,
			view = {
				default = { layout = "diff2_horizontal" },
				merge_tool = { layout = "diff3_mixed" },
			},
		},
	},

	-- Inline git merge conflict navigation & resolution (co, ct, cb, ]x, [x)
	{
		"akinsho/git-conflict.nvim",
		event = "BufReadPost",
		opts = {
			default_mappings = true,
			disable_diagnostics = true,
		},
	},
}
