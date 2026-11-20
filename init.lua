require("vim._core.ui2").enable({})

require("colorscheme")

require("options")
require("keymaps")
require("diagnostics")
require("autocomplete")

if vim.env.TERM_PROGRAM == "rex" then
  vim.cmd("colorscheme rex")
else
  vim.cmd("colorscheme catppuccin")
end
