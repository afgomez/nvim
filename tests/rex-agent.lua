-- Run from the config directory: nvim --headless -u NONE -l tests/rex-agent.lua
vim.opt.runtimepath:prepend(vim.fn.getcwd())

local original_system, original_notify, original_select = vim.system, vim.notify, vim.ui.select
local original_cwd, original_selection = vim.fn.getcwd(), vim.o.selection
local original_rex_block = vim.env.REX_BLOCK
local temp = vim.fn.tempname()
local checks = 0

local SESSION = "session:test"
local NVIM_BLOCK = "block:nvim"
local NVIM_WINDOW = "window:editor"

-- State reset before every check.
local calls, notifications, results, spawn_error, agents, picks, pick_answer

local function eq(expected, actual)
  assert(
    vim.deep_equal(expected, actual),
    "expected " .. vim.inspect(expected) .. ", got " .. vim.inspect(actual)
  )
end

local function agent(name, window_id)
  return {
    app = name,
    block_id = "block:" .. name,
    window_id = window_id,
    window_label = window_id == NVIM_WINDOW and "Editor" or "Other",
  }
end

local function reset(session_agents)
  calls, notifications, results, spawn_error = {}, {}, {}, nil
  agents = session_agents or { agent("claude", NVIM_WINDOW) }
  picks, pick_answer = {}, 1
  vim.env.REX_BLOCK = NVIM_BLOCK
end

local discover_call = { kind = "discover" }
local function paste_call(text, block)
  return {
    kind = "block.event",
    input = {
      session_id = SESSION,
      block_id = block or "block:claude",
      event = { type = "paste", payload = { text = text } },
    },
  }
end
local function focus_call(block)
  return {
    kind = "session.focus_block",
    input = { session_id = SESSION, block_id = block or "block:claude" },
  }
end

vim.system = function(args, options, on_exit)
  assert(options.text == true)
  if spawn_error then
    error(spawn_error)
  end
  assert(args[1] == "rex", "expected a rex call, got " .. vim.inspect(args))

  local input = vim.json.decode(options.stdin)
  local result = table.remove(results, 1) or {}
  result.code = result.code or 0
  if args[2] == "do" then
    eq({ "rex", "do", "-b", NVIM_BLOCK, "-e" }, vim.list_slice(args, 1, 5))
    eq({ "--json", "--args", "-" }, vim.list_slice(args, 7))
    assert(type(input.agents) == "table" and vim.tbl_contains(input.agents, "claude"))
    calls[#calls + 1] = { kind = "discover" }
    result.stdout = result.stdout
      or vim.json.encode({ session_id = SESSION, window_id = NVIM_WINDOW, agents = agents })
  else
    eq({ "rex", "api", "call" }, vim.list_slice(args, 1, 3))
    eq("-", args[5])
    calls[#calls + 1] = { kind = args[4], input = input }
  end
  on_exit(result)
end
vim.notify = function(message, level)
  notifications[#notifications + 1] = { message = message, level = level }
end
vim.ui.select = function(items, opts, on_choice)
  picks[#picks + 1] = vim.tbl_map(opts.format_item, items)
  on_choice(items[pick_answer], pick_answer)
end

local function expect(expected_calls, expected_notifications)
  assert(
    vim.wait(1000, function()
      return #calls == #expected_calls and #notifications == (expected_notifications or 0)
    end),
    "timed out waiting for rex calls: "
      .. vim.inspect({ calls = calls, notifications = notifications })
  )
  vim.wait(20) -- Let any unexpected trailing call arrive.
  eq(expected_calls, calls)
  eq(expected_notifications or 0, #notifications)
  checks = checks + 1
end

local function feed(keys)
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(keys, true, false, true), "xt", false)
end

local ok, err = xpcall(function()
  vim.fn.mkdir(temp .. "/nested path", "p")
  vim.api.nvim_set_current_dir(temp)
  vim.o.selection = "inclusive"
  vim.api.nvim_buf_set_name(0, temp .. "/main.lua")
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { "first", "second", "third" })
  vim.cmd("runtime plugin/rex-agent.lua")
  assert(vim.fn.exists(":RexAgentPasteContext") == 2)
  assert(vim.fn.exists(":RexAgentPasteSelection") == 2)

  vim.g.mapleader = "\\"
  for _, lhs in ipairs({ "<leader>ac", "<D->>", "<D-S-.>" }) do
    eq("<cmd>RexAgentPasteContext!<CR>", vim.fn.maparg(lhs, "n", false, true).rhs)
    eq(":RexAgentPasteContext!<CR>", vim.fn.maparg(lhs, "v", false, true).rhs)
  end
  for _, lhs in ipairs({ "<leader>ap", "<D-M->>", "<D-M-S-.>" }) do
    eq(":RexAgentPasteSelection!<CR>", vim.fn.maparg(lhs, "v", false, true).rhs)
    eq("", vim.fn.maparg(lhs, "n"))
  end

  -- References.
  reset()
  vim.cmd("RexAgentPasteContext")
  expect({ discover_call, paste_call("@main.lua ") })

  reset()
  vim.cmd("2,3RexAgentPasteContext")
  expect({ discover_call, paste_call("@main.lua:2-3 ") })

  reset()
  vim.cmd("2RexAgentPasteContext")
  expect({ discover_call, paste_call("@main.lua:2 ") })

  reset()
  vim.cmd("RexAgentPasteContext!")
  expect({ discover_call, paste_call("@main.lua "), focus_call() })

  reset()
  vim.cmd("2,3RexAgentPasteContext!")
  expect({ discover_call, paste_call("@main.lua:2-3 "), focus_call() })

  reset()
  vim.api.nvim_buf_set_name(0, temp .. "/nested path/file.lua")
  vim.cmd("RexAgentPasteContext")
  expect({ discover_call, paste_call('@"nested path/file.lua" ') })
  vim.api.nvim_buf_set_name(0, temp .. "/main.lua")

  -- Choosing the agent.
  reset({ agent("codex", "window:other"), agent("claude", NVIM_WINDOW) })
  vim.cmd("RexAgentPasteContext")
  expect({ discover_call, paste_call("@main.lua ", "block:claude") })
  eq({}, picks)

  reset({ agent("codex", "window:other") })
  vim.cmd("RexAgentPasteContext!")
  expect({ discover_call, paste_call("@main.lua ", "block:codex"), focus_call("block:codex") })
  eq({}, picks)

  reset({ agent("codex", "window:other"), agent("claude", NVIM_WINDOW), agent("pi", NVIM_WINDOW) })
  pick_answer = 2
  vim.cmd("RexAgentPasteContext!")
  expect({ discover_call, paste_call("@main.lua ", "block:pi"), focus_call("block:pi") })
  eq({ { "claude [Editor]", "pi [Editor]" } }, picks)

  reset({ agent("codex", "window:other"), agent("claude", "window:third") })
  vim.cmd("RexAgentPasteContext")
  expect({ discover_call, paste_call("@main.lua ", "block:codex") })
  eq({ { "codex [Other]", "claude [Other]" } }, picks)

  reset({ agent("codex", "window:other"), agent("claude", "window:third") })
  agents[1].title = "Fix login redirect"
  pick_answer = nil -- Cancelled picker.
  vim.cmd("RexAgentPasteContext!")
  expect({ discover_call })
  eq({ { "codex: Fix login redirect [Other]", "claude [Other]" } }, picks)

  -- The terminal title wins over the status title; custom labels are shown.
  reset({ agent("opencode", NVIM_WINDOW), agent("claude", NVIM_WINDOW) })
  agents[1].title = "Shared session"
  agents[1].terminal_title = "OC | Shared session"
  agents[2].title = "Fix login redirect"
  agents[2].block_label = "Reviewer"
  vim.cmd("RexAgentPasteContext")
  expect({ discover_call, paste_call("@main.lua ", "block:opencode") })
  eq({
    { "opencode: OC | Shared session [Editor]", "claude (Reviewer): Fix login redirect [Editor]" },
  }, picks)

  reset({})
  vim.cmd("RexAgentPasteContext!")
  expect({ discover_call }, 1)
  eq("rex-agent: no agent is running in this Rex session", notifications[1].message)
  eq(vim.log.levels.ERROR, notifications[1].level)

  -- Failures.
  reset()
  vim.env.REX_BLOCK = nil
  vim.cmd("RexAgentPasteContext!")
  expect({}, 1)
  eq("rex-agent: REX_BLOCK is not set; run Neovim inside Rex", notifications[1].message)

  reset()
  results = { { code = 1, stderr = "Error: session not found\n" } }
  vim.cmd("RexAgentPasteContext!")
  expect({ discover_call }, 1)
  eq("rex-agent discover failed: Error: session not found", notifications[1].message)

  reset()
  results = { { code = 0, stdout = "not json" } }
  vim.cmd("RexAgentPasteContext!")
  expect({ discover_call }, 1)
  eq("rex-agent discover failed: unexpected output from rex: not json", notifications[1].message)

  reset()
  results = { {}, { code = 7, stderr = "" } }
  vim.cmd("RexAgentPasteContext!")
  expect({ discover_call, paste_call("@main.lua ") }, 1)
  eq("rex-agent paste failed: exit code 7", notifications[1].message)

  reset()
  results = { {}, {}, { code = 3, stderr = "focus failed" } }
  vim.cmd("RexAgentPasteContext!")
  expect({ discover_call, paste_call("@main.lua "), focus_call() }, 1)
  eq("rex-agent focus failed: focus failed", notifications[1].message)

  reset()
  spawn_error = "rex is missing"
  vim.cmd("RexAgentPasteContext!")
  expect({}, 1)
  assert(notifications[1].message:find("rex-agent discover failed:", 1, true))
  assert(notifications[1].message:find("rex is missing", 1, true))

  reset()
  vim.cmd("enew!")
  vim.cmd("RexAgentPasteContext!")
  expect({}, 1)
  eq("RexAgentPasteContext cannot be used with an unnamed buffer", notifications[1].message)

  -- Selections.
  reset()
  vim.cmd("RexAgentPasteSelection!")
  expect({}, 1)
  eq("RexAgentPasteSelection requires a selection or range", notifications[1].message)

  reset()
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { "abcdef", "second", "third" })
  vim.cmd("2,3RexAgentPasteSelection")
  expect({ discover_call, paste_call("```\nsecond\nthird\n```") })

  reset()
  vim.cmd("1RexAgentPasteSelection!")
  expect({ discover_call, paste_call("```\nabcdef\n```"), focus_call() })

  reset()
  feed("gg0lv2l:RexAgentPasteSelection<CR>")
  expect({ discover_call, paste_call("```\nbcd\n```") })

  reset()
  feed("gg04lv2h:RexAgentPasteSelection<CR>")
  expect({ discover_call, paste_call("```\ncde\n```") })

  reset()
  feed("gg0lvj2l:RexAgentPasteSelection<CR>")
  expect({ discover_call, paste_call("```\nbcdef\nseco\n```") })

  reset()
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { "aπ猫z", "tail" })
  feed("gg0lvl:RexAgentPasteSelection<CR>")
  expect({ discover_call, paste_call("```\nπ猫\n```") })

  reset()
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { "abcd", "efgh", "ijkl" })
  feed("gg0l<C-v>jl:RexAgentPasteSelection<CR>")
  expect({ discover_call, paste_call("```\nbc\nfg\n```") })

  reset()
  feed("ggVj:RexAgentPasteSelection<CR>")
  expect({ discover_call, paste_call("```\nabcd\nefgh\n```") })

  reset()
  feed("gg0lvl<D-M->>")
  expect({ discover_call, paste_call("```\nbc\n```"), focus_call() })

  reset()
  vim.o.selection = "exclusive"
  feed("gg0lv2l:RexAgentPasteSelection<CR>")
  expect({ discover_call, paste_call("```\nbc\n```") })

  reset()
  local large = string.rep("x", 300000)
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { large })
  vim.cmd("1RexAgentPasteSelection")
  expect({ discover_call, paste_call("```\n" .. large .. "\n```") })
end, debug.traceback)

vim.system, vim.notify, vim.ui.select = original_system, original_notify, original_select
vim.env.REX_BLOCK = original_rex_block
vim.o.selection = original_selection
vim.api.nvim_set_current_dir(original_cwd)
vim.fn.delete(temp, "rf")
if not ok then
  error(err)
end
print("Passed " .. checks .. " rex-agent checks and command/keymap registration")
