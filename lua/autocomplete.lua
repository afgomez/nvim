-- Keep automatic completion off by default; LSP attaches opt individual buffers in.
vim.opt.autocomplete = false

vim.opt.complete = "o^10,F^10,.^5,w^5,b^5,u^5"
vim.opt.completeopt = "menuone,noselect,popup,fuzzy,preview"
vim.opt.pumwidth = 40
vim.opt.pumheight = 10

-- Suppress insert-completion status messages, including "Pattern not found".
vim.opt.shortmess:append("c")

-- disable autocomplete for snack prompts
vim.api.nvim_create_autocmd("OptionSet", {
  pattern = "buftype",
  callback = function(ev)
    if vim.v.option_new == "prompt" then
      vim.bo[ev.buf].autocomplete = false
    end
  end,
})

-- Remap "<TAB>" to jump through snippets or accept a completion selection.
vim.keymap.set("i", "<TAB>", function()
  if vim.snippet.active({ direction = 1 }) then
    return "<Cmd>lua vim.snippet.jump(1)<CR>"
  end

  if vim.fn.pumvisible() == 0 then
    return "<TAB>"
  end

  local info = vim.fn.complete_info({ "selected" })
  return info.selected >= 0 and "<C-y>" or "<C-n><C-y>"
end, { expr = true })

-- Remap "<CR>" to accept a selection or let nvim-autopairs handle it.
vim.keymap.set("i", "<CR>", function()
  local info = vim.fn.complete_info({ "mode", "selected" })
  if info.selected >= 0 then
    return vim.keycode("<C-y>")
  end
  return require("nvim-autopairs").autopairs_cr()
end, { expr = true, replace_keycodes = false })

vim.keymap.set("i", "<C-Space>", vim.lsp.completion.get) -- manual trigger
