local M = {}

---@param agent RexAgent
---@return string
function M.format(agent)
  local text = agent.app
  if agent.block_label and agent.block_label ~= "" then
    text = text .. " (" .. agent.block_label .. ")"
  end
  local detail = agent.terminal_title or agent.title
  if detail and detail ~= "" and detail ~= agent.app then
    text = text .. ": " .. detail
  end
  if agent.window_label and agent.window_label ~= "" then
    text = text .. " [" .. agent.window_label .. "]"
  end
  return text
end

---Agents in Neovim's own tab win; otherwise every agent in the session is a
---candidate. One candidate is used directly, several open a picker.
---@param agents RexAgent[]
---@param window_id? string Neovim's own window (tab).
---@param on_choice fun(agent: RexAgent)
---@return string? err
function M.choose(agents, window_id, on_choice)
  local same_tab = vim.tbl_filter(function(agent)
    return window_id ~= nil and agent.window_id == window_id
  end, agents)
  local candidates = #same_tab > 0 and same_tab or agents

  if #candidates == 0 then
    return "no agent is running in this Rex session"
  end
  if #candidates == 1 then
    on_choice(candidates[1])
    return nil
  end

  vim.ui.select(candidates, { prompt = "Send to agent", format_item = M.format }, function(choice)
    if choice then
      on_choice(choice)
    end
  end)
  return nil
end

return M
