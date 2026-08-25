local reference = require("pi_remote.reference")
local runner = require("pi_remote.runner")

local M = {}

local function append(opts)
  local start_line
  local end_line

  if opts.range > 0 then
    start_line = math.min(opts.line1, opts.line2)
    end_line = math.max(opts.line1, opts.line2)
  end

  local value, err = reference.for_buffer(0, start_line, end_line)
  if not value then
    vim.notify(err or "Unable to build a pi-remote reference", vim.log.levels.ERROR)
    return
  end

  runner.append(value, function()
    if opts.bang and vim.fn.executable("pi-focus") == 1 then
      vim.system({ "pi-focus" })
    end
  end)
end

function M.setup()
  vim.api.nvim_create_user_command("PiAppend", append, {
    bang = true,
    range = true,
    desc = "Append the current file or selection to pi-remote (! focuses pi)",
  })

  vim.keymap.set("n", "<leader>>", "<cmd>PiAppend!<CR>", {
    desc = "Append file to pi-remote",
  })
  vim.keymap.set("v", "<leader>>", ":PiAppend!<CR>", {
    desc = "Append selection to pi-remote",
  })

  vim.keymap.set("n", "<D->>", "<cmd>PiAppend!<CR>", {
    desc = "Append file to pi-remote",
  })
  vim.keymap.set("v", "<D->>", ":PiAppend!<CR>", {
    desc = "Append selection to pi-remote",
  })

  -- Ghostty may report Cmd+> as Cmd+Shift+period via Kitty keyboard protocol.
  vim.keymap.set("n", "<D-S-.>", "<cmd>PiAppend!<CR>", {
    desc = "Append file to pi-remote",
  })
  vim.keymap.set("v", "<D-S-.>", ":PiAppend!<CR>", {
    desc = "Append selection to pi-remote",
  })
end

return M
