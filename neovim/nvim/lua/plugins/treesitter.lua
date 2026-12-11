return {
	{ "tpope/vim-repeat" },
	{
		-- `main` is a full rewrite (needs nvim >= 0.12, the `tree-sitter` CLI and a C compiler):
		-- no configs.setup / query_predicates; highlight, indent and folds are wired up by hand below.
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		version = false,
		lazy = false, -- the plugin does not support lazy-loading
		build = ":TSUpdate",
		keys = {
			-- incremental selection: nvim 0.12 built-in `an` / `in` (replaces the plugin's old module)
			{ "<c-space>", "van", remap = true, desc = "Increment Selection" },
			{ "<c-space>", "an", mode = "x", remap = true, desc = "Increment Selection" },
			{ "<bs>", "in", mode = "x", remap = true, desc = "Decrement Selection" },
		},
		opts = {
			ensure_installed = {
				"bash",
				"diff",
				"html",
				"lua",
				"luadoc",
				"python",
				"vim",
				"vimdoc",
				"yaml",
				"javascript",
				"typescript",
				"vue",
				"css",
				"markdown",
				"markdown_inline",
			},
		},
		---@param opts { ensure_installed: string[] }
		config = function(_, opts)
			require("nvim-treesitter").setup()
			-- async; already-installed parsers are skipped
			require("nvim-treesitter").install(Myutil.dedup(opts.ensure_installed))

			vim.api.nvim_create_autocmd("FileType", {
				group = vim.api.nvim_create_augroup("ts_start", { clear = true }),
				callback = function(ev)
					if pcall(vim.treesitter.start, ev.buf) then
						vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
					end
				end,
			})
		end,
	},

	{
		"nvim-treesitter/nvim-treesitter-textobjects",
		branch = "main", -- must match nvim-treesitter's branch (see above)
		event = "VeryLazy",
		config = function()
			require("nvim-treesitter-textobjects").setup({
				select = {
					-- Automatically jump forward to textobj, similar to targets.vim
					lookahead = true,
					selection_modes = {
						["@parameter.outer"] = "v", -- charwise
						["@function.outer"] = "V", -- line wise
						["@class.outer"] = "<c-v>", -- blockwise
					},
					include_surrounding_whitespace = false,
				},
				move = { set_jumps = true },
			})

			local select = require("nvim-treesitter-textobjects.select")
			for lhs, spec in pairs({
				af = { "@function.outer", "Select outer part of a function" },
				["if"] = { "@function.inner", "Select inner part of a function" },
				ac = { "@class.outer", "Select outer part of a class" },
				ic = { "@class.inner", "Select inner part of a class" },
			}) do
				vim.keymap.set({ "x", "o" }, lhs, function()
					select.select_textobject(spec[1], "textobjects")
				end, { desc = spec[2] })
			end
			vim.keymap.set({ "x", "o" }, "as", function()
				select.select_textobject("@local.scope", "locals")
			end, { desc = "Select language scope" })

			-- In diff mode we want the default vim `]c` / `[c` instead of the treesitter class motions.
			local move = require("nvim-treesitter-textobjects.move")
			local function mv(fn, key, query, desc)
				vim.keymap.set({ "n", "x", "o" }, key, function()
					if vim.wo.diff and key:find("[%]%[][cC]") then
						return vim.cmd("normal! " .. key)
					end
					move[fn](query, "textobjects")
				end, { desc = desc })
			end
			mv("goto_next_start", "]f", "@function.outer", "Next function start")
			mv("goto_next_start", "]c", "@class.outer", "Next class start")
			mv("goto_next_start", "]a", "@parameter.inner", "Next parameter start")
			mv("goto_next_end", "]F", "@function.outer", "Next function end")
			mv("goto_next_end", "]C", "@class.outer", "Next class end")
			mv("goto_next_end", "]A", "@parameter.inner", "Next parameter end")
			mv("goto_previous_start", "[f", "@function.outer", "Previous function start")
			mv("goto_previous_start", "[c", "@class.outer", "Previous class start")
			mv("goto_previous_start", "[a", "@parameter.inner", "Previous parameter start")
			mv("goto_previous_end", "[F", "@function.outer", "Previous function end")
			mv("goto_previous_end", "[C", "@class.outer", "Previous class end")
			mv("goto_previous_end", "[A", "@parameter.inner", "Previous parameter end")

			local ts_repeat_move = require("nvim-treesitter-textobjects.repeatable_move")
			-- vim way: ; goes to the direction you were moving
			vim.keymap.set({ "n", "x", "o" }, ";", ts_repeat_move.repeat_last_move)
			vim.keymap.set({ "n", "x", "o" }, ",", ts_repeat_move.repeat_last_move_opposite)

			-- make builtin f, F, t, T also repeatable with ; and ,
			vim.keymap.set({ "n", "x", "o" }, "f", ts_repeat_move.builtin_f_expr, { expr = true })
			vim.keymap.set({ "n", "x", "o" }, "F", ts_repeat_move.builtin_F_expr, { expr = true })
			vim.keymap.set({ "n", "x", "o" }, "t", ts_repeat_move.builtin_t_expr, { expr = true })
			vim.keymap.set({ "n", "x", "o" }, "T", ts_repeat_move.builtin_T_expr, { expr = true })
		end,
	},
}
