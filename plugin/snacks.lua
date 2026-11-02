vim.pack.add({ "https://github.com/folke/snacks.nvim" })

require("snacks").setup({
  -- File (and others) picker
  picker = {
    enabled = true,
    sources = {
      files = {
        hidden = true,
        follow = true,
      },
      lsp_symbols = {
        filter = { default = true },
      },
    },
    matcher = {
      frecency = true,
    },
    formatters = {
      file = { filename_first = true },
    },
    layout = {
      -- preset = "vertical",
      -- hidden = { "preview" },
      -- layout = {
      --   row = 3,
      --   max_height = 20,
      -- },
    },

    -- used for things like LSP actions
    ui_select = true,
    win = {
      input = {
        keys = {
          ["<Esc>"] = { "close", mode = { "n", "i" } },
        },
      },
    },
  },
})

vim.api.nvim_create_user_command("Gbrowse", function(opts)
  Snacks.gitbrowse({
    what = "permalink",
    line_start = opts.line1,
    line_end = opts.line2,
  })
end, { range = true, desc = "Open lines on GitHub" })

vim.keymap.set("n", "<leader>f", function()
  Snacks.picker.files()
end, { desc = "Find files" })

vim.keymap.set("n", "<D-p>", function()
  Snacks.picker.files()
end, { desc = "Find files" })

vim.keymap.set("n", "<leader>b", function()
  Snacks.picker.buffers()
end, { desc = "Find buffers" })

vim.keymap.set("n", "<leader>s", function()
  Snacks.picker.lsp_symbols()
end, { desc = "Find buffers" })

vim.keymap.set("n", "<leader>S", function()
  Snacks.picker.lsp_workspace_symbols()
end, { desc = "Find buffers" })

vim.keymap.set("n", "<leader>/", function()
  Snacks.picker.grep()
end, { desc = "Live grep" })
