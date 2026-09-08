vim.diagnostic.config({
  virtual_text = true,
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = " ⏺",
      [vim.diagnostic.severity.WARN] = " ⏺",
      [vim.diagnostic.severity.INFO] = " ⏺",
      [vim.diagnostic.severity.HINT] = " ⏺",
    },
  },

  severity_sort = true,

  float = {
    header = "",
  },
  jump = {
    on_jump = function(_, bufnr)
      vim.diagnostic.open_float({
        bufnr = bufnr,
        scope = "cursor",
        focus = false,
      })
    end,
  },
})
