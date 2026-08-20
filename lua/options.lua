vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- Default Ident settings
-- Will be overriden by Editorconfig, or for specific languages (i.e. Lua)
vim.o.tabstop = 2
vim.o.shiftwidth = 2
vim.o.softtabstop = 2
vim.o.expandtab = true

-- Autoindent
vim.o.autoindent = true
vim.o.smartindent = true

-- Buffers and Files
vim.o.hidden = true
vim.o.autoread = true
vim.o.autowriteall = true

vim.o.swapfile = false

vim.o.undofile = true
vim.o.undodir = vim.fn.stdpath("cache") .. "/undo"

-- Mouse
vim.o.mouse = "a"

-- Windows/Splits
vim.o.splitright = true
vim.o.splitbelow = true

-- Use the system clipboard
vim.o.clipboard = "unnamed,unnamedplus"

-- Fold
--
vim.o.foldlevel = 9999
vim.o.foldmethod = "expr"
vim.o.foldexpr = "v:lua.vim.treesitter.foldexpr()"

-- Search & Substitute
vim.o.hlsearch = true
vim.o.incsearch = true
vim.o.ignorecase = true
vim.o.smartcase = true

vim.o.grepprg = "rg --vimgrep --no-heading --smart-case --hidden"
vim.o.grepformat = "%f:%l:%c:%m"

-- UI
vim.o.number = true
vim.o.signcolumn = "yes"

vim.o.cursorline = true
vim.o.virtualedit = "block"

vim.o.scrolloff = 8

vim.o.termguicolors = true

vim.o.wrap = false
vim.o.linebreak = true
vim.o.showbreak = "↪"

vim.o.winborder = "rounded"

-- Statusline
vim.o.showmode = false
vim.o.cmdheight = 2

-- Timings
vim.opt.updatetime = 250
vim.opt.timeoutlen = 500

-- Fill empty diff blocks with a nice pattern
vim.opt.fillchars:append({ diff = "╱" })

-- Select like other editors
vim.o.selection = "exclusive"
