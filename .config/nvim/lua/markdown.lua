vim.pack.add({
	"https://github.com/nvim-treesitter/nvim-treesitter",
	"https://github.com/MeanderingProgrammer/render-markdown.nvim",
})

require("render-markdown").setup({
	file_types = { "markdown" },
	-- Render only while reading; insert/visual modes show the raw markdown.
	render_modes = { "n", "c" },
	heading = {
		position = "inline",
		width = "block",
		border = true,
	},
	code = {
		width = "block",
		border = "thin",
		left_pad = 1,
		right_pad = 1,
		language_name = true,
	},
	pipe_table = {
		preset = "round",
		cell = "padded",
	},
	bullet = { right_pad = 1 },
	checkbox = { right_pad = 1 },
	latex = { enabled = vim.fn.executable("utftex") == 1 or vim.fn.executable("latex2text") == 1 },
	completions = { lsp = { enabled = true } },
	sign = { enabled = false },
})

-- Toggle rendering for the current markdown buffer (raw source to edit a table).
vim.keymap.set("n", "<leader>mr", "<cmd>RenderMarkdown buf_toggle<CR>", { desc = "Render markdown toggle" })

-- Reading width and prose behavior for markdown buffers. Neovim has no window
-- padding, so the cap is the source line length (88, matching colorcolumn):
-- insert-mode wrapping keeps new prose at or below it, and long lines that
-- already exist soft-wrap at word boundaries.
vim.api.nvim_create_autocmd("FileType", {
	pattern = "markdown",
	group = vim.api.nvim_create_augroup("markdown-prose", { clear = true }),
	callback = function()
		vim.opt_local.wrap = true
		vim.opt_local.linebreak = true
		vim.opt_local.breakindent = true
		vim.opt_local.showbreak = ""
		vim.opt_local.textwidth = 88
		vim.opt_local.formatoptions:append("t")
		vim.opt_local.spell = true
		vim.opt_local.spelllang = { "en", "es" }
		-- render-markdown sets conceallevel=3 per window while rendering, and
		-- restores this value when it stops.
		vim.opt_local.conceallevel = 0
	end,
})
