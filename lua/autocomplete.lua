vim.opt.autocomplete = true

vim.opt.complete = ".^5,w^5,b^5,u^5,o^10,F^10"
vim.opt.completeopt = "menuone,noselect,popup,fuzzy,preview"
vim.opt.pumwidth = 40
vim.opt.pumheight = 10

-- disable autocomplete for snack prompts
vim.api.nvim_create_autocmd("OptionSet", {
  pattern = "buftype",
  callback = function(ev)
    if vim.v.option_new == "prompt" then
      vim.bo[ev.buf].autocomplete = false
    end
  end,
})

vim.keymap.set("i", "<Tab>", function()
  local info = vim.fn.complete_info({ "mode", "selected" })
  if info.mode == "" then
    return "<Tab>"
  end
  return info.selected >= 0 and "<C-y>" or "<C-n><C-y>"
end, { expr = true })

vim.keymap.set("i", "<C-Space>", vim.lsp.completion.get) -- manual trigger
