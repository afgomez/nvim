vim.opt_local.scrolloff = 0
vim.opt_local.number = false
vim.opt_local.cursorline = true
vim.opt_local.textwidth = 0
vim.opt_local.buflisted = false
vim.opt_local.signcolumn = "no"
vim.opt_local.colorcolumn = ""

vim.keymap.set("n", "<Esc>", ":cclose<bar>lclose<CR>", { buffer = true, silent = true })
