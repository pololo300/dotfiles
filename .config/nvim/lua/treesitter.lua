vim.pack.add({
	{ src = "https://github.com/nvim-treesitter/nvim-treesitter" },
})

-- nvim-treesitter is on the `main` branch: it only installs parsers and ships
-- queries. Highlighting/folding are core Neovim features and must be started
-- per buffer; the old `setup{ auto_install, highlight }` options are gone.
-- After `:PackUpdate` (plugin update), run `:TSUpdate` so parser revisions
-- keep matching the plugin.
local parsers = {
	"bash",
	"c",
	"comment",
	"css",
	"csv",
	"diff",
	"git_config",
	"gitcommit",
	"go",
	"html",
	"javascript",
	"json",
	"latex",
	"lua",
	"luadoc",
	"markdown",
	"markdown_inline",
	"python",
	"query",
	"regex",
	"sql",
	"toml",
	"tsx",
	"typescript",
	"vim",
	"vimdoc",
	"yaml",
}

-- No-op for parsers that are already installed; missing ones are fetched in
-- the background on startup.
require("nvim-treesitter").install(parsers)

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("treesitter-start", { clear = true }),
	callback = function(ev)
		if vim.treesitter.highlighter.active[ev.buf] then
			return
		end
		-- Runtime ftplugins start treesitter for some filetypes already.
		-- `pcall` keeps buffers whose language has no parser (or no grammar
		-- yet) from raising E5113.
		pcall(vim.treesitter.start, ev.buf)
	end,
})
