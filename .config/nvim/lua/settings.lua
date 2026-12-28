-- sync clipboard with OS
vim.schedule(function()
	vim.opt.clipboard = "unnamedplus"
end)

vim.opt.mouse = "a"
vim.opt.termguicolors = true
vim.opt.swapfile = false
vim.opt.autoindent = true
vim.opt.colorcolumn = "88"

-- line options
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.breakindent = true
vim.opt.cursorline = true
vim.opt.scrolloff = 10
vim.opt.tabstop = 4 -- Number of spaces for a tab
vim.opt.softtabstop = 4 -- Number of spaces for a tab when editing
vim.opt.shiftwidth = 4 -- Number of spaces for autoindent
vim.opt.timeoutlen = 300
vim.opt.ttimeoutlen = 10
vim.opt.wrap = false

-- Case-insensitive searching UNLESS \C or one or more capital letters in the search
-- term
vim.o.ignorecase = true
vim.o.smartcase = true

-- rounded panels
vim.opt.winborder = "rounded"

-- treesitter-based code folding
vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.opt.foldlevel = 99 -- start with everything unfolded
vim.opt.foldlevelstart = 99
vim.opt.foldenable = true

vim.opt.conceallevel = 0
vim.opt.wildmenu = true
vim.opt.wildmode = "longest:full,full"
vim.opt.wildignore = "*.o,*.obj,*.pyc,*.class,*.swp,*.bak"

-- Highlight when yanking (copying) text
--  Try it with `yap` in normal mode
--  See `:help vim.highlight.on_yank()`
vim.api.nvim_create_autocmd("TextYankPost", {
	desc = "Highlight when yanking (copying) text",
	group = vim.api.nvim_create_augroup("highlight-yank", { clear = true }),
	callback = function()
		vim.hl.on_yank()
	end,
})
