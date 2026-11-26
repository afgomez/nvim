local reference = require("rex-agent.reference")
local rex = require("rex-agent.rex")
local selection = require("rex-agent.selection")
local target = require("rex-agent.target")

local M = {}

M.config = {
  -- Program names (or script names for node/python agents) that count as agents.
  agents = {
    "aider",
    "amp",
    "claude",
    "codex",
    "copilot",
    "crush",
    "cursor-agent",
    "droid",
    "gemini",
    "goose",
    "opencode",
    "pi",
    "qwen",
  },
}

---Send text to an agent running in this Rex session.
---@param text string
---@param focus? boolean Focus the agent after pasting.
function M.send(text, focus)
  local self_block = vim.env.REX_BLOCK
  if not self_block or self_block == "" then
    vim.notify("rex-agent: REX_BLOCK is not set; run Neovim inside Rex", vim.log.levels.ERROR)
    return
  end

  rex.discover(self_block, M.config.agents, function(found)
    local err = target.choose(found.agents, found.window_id, function(agent)
      rex.paste(found.session_id, agent, text, focus and function()
        rex.focus(found.session_id, agent)
      end or nil)
    end)
    if err then
      vim.notify("rex-agent: " .. err, vim.log.levels.ERROR)
    end
  end)
end

local function paste_context(opts)
  local start_line
  local end_line

  if opts.range > 0 then
    start_line = math.min(opts.line1, opts.line2)
    end_line = math.max(opts.line1, opts.line2)
  end

  local value, err = reference.for_buffer(0, start_line, end_line)
  if not value then
    vim.notify(err or "Unable to build a rex-agent reference", vim.log.levels.ERROR)
    return
  end

  M.send(value, opts.bang)
end

local function paste_selection(opts)
  if opts.range == 0 then
    vim.notify("RexAgentPasteSelection requires a selection or range", vim.log.levels.ERROR)
    return
  end
  M.send(selection.fenced(opts), opts.bang)
end

---@param opts? { agents?: string[] }
function M.setup(opts)
  M.config = vim.tbl_extend("force", M.config, opts or {})

  vim.api.nvim_create_user_command("RexAgentPasteContext", paste_context, {
    bang = true,
    range = true,
    desc = "Paste the current file or selection reference as agent context (! focuses it)",
  })
  vim.api.nvim_create_user_command("RexAgentPasteSelection", paste_selection, {
    bang = true,
    range = true,
    desc = "Paste selected text in triple backticks (! focuses the agent)",
  })

  -- Terminals may encode > as Shift+period via the Kitty keyboard protocol.
  for _, lhs in ipairs({ "<leader>ac", "<D->>", "<D-S-.>" }) do
    vim.keymap.set("n", lhs, "<cmd>RexAgentPasteContext!<CR>", {
      desc = "Paste file reference as agent context",
    })
    vim.keymap.set("v", lhs, ":RexAgentPasteContext!<CR>", {
      desc = "Paste selection reference as agent context",
    })
  end

  for _, lhs in ipairs({ "<leader>ap", "<D-M->>", "<D-M-S-.>" }) do
    vim.keymap.set("v", lhs, ":RexAgentPasteSelection!<CR>", {
      desc = "Paste selected text to agent",
    })
  end
end

return M
