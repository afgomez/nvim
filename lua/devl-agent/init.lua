local reference = require("devl-agent.reference")
local runner = require("devl-agent.runner")
local selection = require("devl-agent.selection")

local M = {}

local function paste_context(opts)
  local start_line
  local end_line

  if opts.range > 0 then
    start_line = math.min(opts.line1, opts.line2)
    end_line = math.max(opts.line1, opts.line2)
  end

  local value, err = reference.for_buffer(0, start_line, end_line)
  if not value then
    vim.notify(err or "Unable to build a devl-agent reference", vim.log.levels.ERROR)
    return
  end

  runner.paste(value, opts.bang and runner.focus or nil)
end

local function paste_selection(opts)
  if opts.range == 0 then
    vim.notify("DevlAgentPasteSelection requires a selection or range", vim.log.levels.ERROR)
    return
  end
  runner.paste(selection.fenced(opts), opts.bang and runner.focus or nil)
end

function M.setup()
  vim.api.nvim_create_user_command("DevlAgentPasteContext", paste_context, {
    bang = true,
    range = true,
    desc = "Paste the current file or selection reference as agent context (! focuses it)",
  })
  vim.api.nvim_create_user_command("DevlAgentPasteSelection", paste_selection, {
    bang = true,
    range = true,
    desc = "Paste selected text in triple backticks (! focuses the agent)",
  })

  -- Terminals may encode > as Shift+period via the Kitty keyboard protocol.
  for _, lhs in ipairs({ "<leader>ac", "<D->>", "<D-S-.>" }) do
    vim.keymap.set("n", lhs, "<cmd>DevlAgentPasteContext!<CR>", {
      desc = "Paste file reference as agent context",
    })
    vim.keymap.set("v", lhs, ":DevlAgentPasteContext!<CR>", {
      desc = "Paste selection reference as agent context",
    })
  end

  for _, lhs in ipairs({ "<leader>ap", "<D-M->>", "<D-M-S-.>" }) do
    vim.keymap.set("v", lhs, ":DevlAgentPasteSelection!<CR>", {
      desc = "Paste selected text to agent",
    })
  end
end

return M
