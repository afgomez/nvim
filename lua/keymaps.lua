-- Note: plugin specific keymaps are mapped in the plugins themselves
--

-- Don't do anything with space, since it's the leader
vim.keymap.set({ "n", "v" }, "<Space>", "<Nop>", { silent = true })

-- Remap for dealing with word wrap
vim.keymap.set("n", "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })
vim.keymap.set("n", "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })

-- Buffer switching
vim.keymap.set(
  "n",
  "<leader><leader>",
  "<c-^>",
  { noremap = true, silent = true, desc = "Jump to previous buffer" }
)

-- Don't open help
vim.keymap.set({ "n", "i" }, "<F1>", "<Nop>", { silent = true, noremap = true })

-- macOS keymaps
vim.keymap.set({ "n", "i" }, "<D-s>", "<cmd>w<CR>", { silent = true, noremap = true })
