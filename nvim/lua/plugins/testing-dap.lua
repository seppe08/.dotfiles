return {
	-- JS/TS test adapters (Python neotest-python & nvim-dap-python are configured by LazyVim lang.python + test.core + dap.core)
	{
		"nvim-neotest/neotest",
		dependencies = {
			"nvim-neotest/neotest-jest",
			"marilari88/neotest-vitest",
		},
		opts = {
			adapters = {
				["neotest-jest"] = {},
				["neotest-vitest"] = {},
			},
		},
	},
}
