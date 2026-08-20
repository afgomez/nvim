vim.pack.add({ "https://github.com/stevearc/oil.nvim" })

require("oil").setup({
  skip_confirm_for_simple_edits = true,
  watch_for_changes = true,

  lsp_file_methods = {
    autosave_changes = true,
  },

  view_options = {
    show_hidden = true,
    is_always_hidden = function(name, _)
      local entries = { ".git", ".jj" }
      return vim.tbl_contains(entries, name)
    end,
  },
})

vim.keymap.set("n", "-", "<CMD>Oil<CR>", { desc = "Open parent directory" })
