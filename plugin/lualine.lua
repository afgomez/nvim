vim.pack.add({ "https://github.com/nvim-lualine/lualine.nvim" })

local filename_settings =
  { "filename", path = 1, symbols = { modified = "●", readonly = "󰌾" } }

require("lualine").setup({
  options = { section_separators = "", component_separators = "" },
  sections = {
    lualine_b = { "branch" },
    lualine_c = {
      "diagnostics",
      filename_settings,
    },
    lualine_x = { "filetype" },
  },
  inactive_sections = {
    lualine_c = { filename_settings },
  },
})

vim.o.showmode = false
