local M = {}

-- This chunk runs inside Rex via `rex do -e`, not in Neovim, so the whole
-- session is inspected with a single process instead of one per pane.
M.DISCOVER = [[
local wanted = {}
for _, name in ipairs(rex.args.agents or {}) do
  wanted[name:lower()] = true
end

local function agent_name(value)
  if type(value) ~= "string" then
    return nil
  end
  local name = (value:match("([^/\\]+)$") or value):lower()
  -- Login shells prefix argv0 with -, npm bins often keep their extension.
  name = name:gsub("^%-", ""):gsub("%.[cm]?js$", ""):gsub("%.py$", ""):gsub("%.exe$", "")
  if wanted[name] then
    return name
  end
end

-- script is what an interpreter such as node or python runs, so agents
-- written in JavaScript or Python are found by their own name.
local function process_agent(proc)
  if proc then
    return agent_name(proc.script)
      or agent_name(proc.argv0)
      or agent_name(proc.name)
      or agent_name(proc.invoked_path)
  end
end

local function detect(creator, block_id)
  local proc = rex.block.call(creator, "process", { block_id = block_id })
  local fg = proc and proc.foreground
  if not fg then
    return nil
  end

  -- Agents running a tool have a child in the foreground; look up the chain.
  local app = process_agent(fg)
  for _, ancestor in ipairs(proc.ancestors or {}) do
    app = app or process_agent(ancestor)
  end

  -- Status records (OSC 7501) catch agents running under a generic binary
  -- such as node; only trust records owned by the current foreground process.
  local title
  local status = rex.block.call(creator, "program_status", { block_id = block_id })
  for _, record in ipairs(status and status.records or {}) do
    local owner = record.owner
    if owner and owner.pid == fg.pid and owner.name == fg.name then
      app = app or agent_name(record.effective_app)
      if not title and record.title and record.title ~= "" then
        title = record.title
      end
    end
  end

  if not app then
    return nil
  end

  -- The terminal title (OSC 0/2) tells apart agents that share a status
  -- title; skip one left behind by a program that has exited.
  local live = { [fg.pid] = true }
  for _, ancestor in ipairs(proc.ancestors or {}) do
    live[ancestor.pid] = true
  end
  local term = rex.block.call(creator, "title", { block_id = block_id })
  local terminal_title = term and term.title
  if terminal_title == "" or (term and term.owner and not live[term.owner.pid]) then
    terminal_title = nil
  end

  return app, title, terminal_title
end

local view = assert(rex.session.view({}))
local result = { session_id = view.session_id or rex.session_id, agents = {} }

for _, window in ipairs(view.windows or {}) do
  for _, layer in ipairs(window.layers or {}) do
    for _, block in ipairs(layer.blocks or {}) do
      if block.block_id == rex.block_id then
        result.window_id = window.window_id
      elseif block.creator_name == "com.superlogical.terminal" then
        local app, title, terminal_title = detect(block.creator_name, block.block_id)
        -- Leave out the default label, such as "shell", which every pane has.
        local label = block.label
        if label == (block.flavor or ""):match("[^.]+$") then
          label = nil
        end
        if app then
          result.agents[#result.agents + 1] = {
            block_id = block.block_id,
            block_label = label,
            terminal_title = terminal_title,
            window_id = window.window_id,
            window_label = window.label,
            app = app,
            title = title,
          }
        end
      end
    end
  end
end

return result
]]

local function fail(action, message)
  vim.schedule(function()
    vim.notify("rex-agent " .. action .. " failed: " .. message, vim.log.levels.ERROR)
  end)
end

---@param action string
---@param args string[]
---@param input table JSON-encoded and sent on stdin.
---@param on_success? fun(stdout: string)
local function run(action, args, input, on_success)
  local ok, err = pcall(
    vim.system,
    args,
    { text = true, stdin = vim.json.encode(input) },
    function(result)
      if result.code ~= 0 then
        local message = vim.trim(result.stderr or "")
        fail(action, message ~= "" and message or ("exit code " .. result.code))
      elseif on_success then
        vim.schedule(function()
          on_success(result.stdout or "")
        end)
      end
    end
  )
  if not ok then
    fail(action, tostring(err))
  end
end

---@class RexAgent
---@field block_id string
---@field block_label? string Only when set by the user.
---@field terminal_title? string Set by the program with OSC 0/2.
---@field window_id string
---@field window_label? string
---@field app string
---@field title? string

---@class RexAgentDiscovery
---@field session_id string
---@field window_id? string Neovim's own window (tab).
---@field agents RexAgent[]

---@param self_block string Neovim's block ($REX_BLOCK).
---@param agent_names string[]
---@param on_result fun(result: RexAgentDiscovery)
function M.discover(self_block, agent_names, on_result)
  local args = { "rex", "do", "-b", self_block, "-e", M.DISCOVER, "--json", "--args", "-" }
  run("discover", args, { agents = agent_names }, function(stdout)
    local ok, result = pcall(vim.json.decode, stdout, { luanil = { object = true, array = true } })
    if not ok or type(result) ~= "table" then
      fail("discover", "unexpected output from rex: " .. vim.trim(stdout))
      return
    end
    result.agents = result.agents or {}
    on_result(result)
  end)
end

---@param session_id string
---@param agent RexAgent
---@param text string
---@param on_success? fun()
function M.paste(session_id, agent, text, on_success)
  -- A native paste event avoids per-keystroke completion, such as @ file pickers.
  run("paste", { "rex", "api", "call", "block.event", "-" }, {
    session_id = session_id,
    block_id = agent.block_id,
    event = { type = "paste", payload = { text = text } },
  }, on_success)
end

---@param session_id string
---@param agent RexAgent
function M.focus(session_id, agent)
  run("focus", { "rex", "api", "call", "session.focus_block", "-" }, {
    session_id = session_id,
    block_id = agent.block_id,
  })
end

return M
