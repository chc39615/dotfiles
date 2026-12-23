return {
	{
		"MeanderingProgrammer/render-markdown.nvim",
		ft = "markdown",
		dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
		keys = {
			{ "<leader>um", "<cmd>RenderMarkdown buf_toggle<cr>", ft = "markdown", desc = "Toggle Markdown Render" },
		},
		opts = {
			completions = { lsp = { enabled = true } },
			-- horizontal line between table rows
			pipe_table = { grid = true },
			-- keep the cursor line rendered in normal mode (insert mode still shows raw text)
			anti_conceal = { enabled = false },
			win_options = { concealcursor = { rendered = "nc" } },
		},
	},
}
