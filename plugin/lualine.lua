vim.pack.add({ "https://github.com/nvim-lualine/lualine.nvim" })

local FiletypeIcon = require("lualine.components.filetype"):extend()

function FiletypeIcon:apply_icon()
  FiletypeIcon.super.apply_icon(self)
  -- The built-in component appends a space to every icon.
  self.status = self.status:gsub(" (%%#)", "%1"):gsub(" $", "")
end

local filename_settings = {
  "filename",
  path = 1,
  symbols = { modified = "●", readonly = "󰌾" },
}

local filetype_settings = {
  FiletypeIcon,
  icon_only = true,
  padding = { left = 1, right = 0 },
}

require("lualine").setup({
  options = { section_separators = "", component_separators = "" },
  sections = {
    lualine_b = { "branch" },
    lualine_c = {
      "diagnostics",
      filetype_settings,
      filename_settings,
    },
    lualine_x = {},
  },
  inactive_sections = {
    lualine_c = {
      vim.tbl_extend("force", filetype_settings, { colored = false }),
      filename_settings,
    },
  },
})

vim.o.showmode = false
