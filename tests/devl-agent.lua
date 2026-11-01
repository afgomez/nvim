-- Run from the config directory: nvim --headless -u NONE -l tests/devl-agent.lua
vim.opt.runtimepath:prepend(vim.fn.getcwd())

local original_system, original_notify = vim.system, vim.notify
local original_cwd, original_selection = vim.fn.getcwd(), vim.o.selection
local temp = vim.fn.tempname()
local calls, notifications, results, spawn_error
local checks = 0

local function eq(expected, actual)
  assert(
    vim.deep_equal(expected, actual),
    "expected " .. vim.inspect(expected) .. ", got " .. vim.inspect(actual)
  )
end

local function reset()
  calls, notifications, results, spawn_error = {}, {}, {}, nil
end

local function paste_call(text)
  return { args = { "devl-agent", "paste" }, stdin = text }
end
local focus_call = { args = { "devl-agent", "focus" } }

vim.system = function(args, options, on_exit)
  assert(options.text == true)
  calls[#calls + 1] = { args = vim.deepcopy(args), stdin = options.stdin }
  if spawn_error then
    error(spawn_error)
  end
  on_exit(table.remove(results, 1) or { code = 0, stderr = "" })
end
vim.notify = function(message, level)
  notifications[#notifications + 1] = { message = message, level = level }
end

local function expect(expected_calls, expected_notifications)
  assert(
    vim.wait(1000, function()
      return #calls == #expected_calls and #notifications == (expected_notifications or 0)
    end),
    "timed out waiting for devl-agent command"
  )
  eq(expected_calls, calls)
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
  vim.cmd("runtime plugin/devl-agent.lua")
  assert(vim.fn.exists(":DevlAgentPasteContext") == 2)
  assert(vim.fn.exists(":DevlAgentPasteSelection") == 2)

  for _, lhs in ipairs({ "<leader>>", "<D->>", "<D-S-.>" }) do
    for _, mode in ipairs({ "n", "v" }) do
      local mapping = vim.fn.maparg(lhs, mode, false, true)
      local expected = mode == "n" and "<cmd>DevlAgentPasteContext!<CR>"
        or ":DevlAgentPasteContext!<CR>"
      eq(expected, mapping.rhs)
    end
  end
  for _, lhs in ipairs({ "<D-M->>", "<D-M-S-.>" }) do
    eq(":DevlAgentPasteSelection!<CR>", vim.fn.maparg(lhs, "v", false, true).rhs)
    eq("", vim.fn.maparg(lhs, "n"))
  end

  reset()
  vim.cmd("DevlAgentPasteContext")
  expect({ paste_call("@main.lua ") })

  reset()
  vim.cmd("2,3DevlAgentPasteContext")
  expect({ paste_call("@main.lua:2-3 ") })

  reset()
  vim.cmd("2DevlAgentPasteContext")
  expect({ paste_call("@main.lua:2 ") })

  reset()
  vim.cmd("DevlAgentPasteContext!")
  expect({ paste_call("@main.lua "), focus_call })

  reset()
  vim.cmd("2,3DevlAgentPasteContext!")
  expect({ paste_call("@main.lua:2-3 "), focus_call })

  reset()
  vim.api.nvim_buf_set_name(0, temp .. "/nested path/file.lua")
  vim.cmd("DevlAgentPasteContext")
  expect({ paste_call('@"nested path/file.lua" ') })

  reset()
  results = { { code = 3, stderr = "no Agent pane\n" } }
  vim.cmd("DevlAgentPasteContext!")
  expect({ paste_call('@"nested path/file.lua" ') }, 1)
  eq("devl-agent paste failed: no Agent pane", notifications[1].message)
  assert(notifications[1].level == vim.log.levels.ERROR)

  reset()
  results = { { code = 7, stderr = "" } }
  vim.cmd("DevlAgentPasteContext")
  expect({ paste_call('@"nested path/file.lua" ') }, 1)
  eq("devl-agent paste failed: exit code 7", notifications[1].message)

  reset()
  results = { { code = 0, stderr = "" }, { code = 3, stderr = "focus failed" } }
  vim.cmd("DevlAgentPasteContext!")
  expect({ paste_call('@"nested path/file.lua" '), focus_call }, 1)
  eq("devl-agent focus failed: focus failed", notifications[1].message)

  reset()
  spawn_error = "devl-agent is missing"
  vim.cmd("DevlAgentPasteContext!")
  expect({ paste_call('@"nested path/file.lua" ') }, 1)
  assert(notifications[1].message:find("devl-agent paste failed:", 1, true))
  assert(notifications[1].message:find("devl-agent is missing", 1, true))

  reset()
  vim.cmd("enew!")
  vim.cmd("DevlAgentPasteContext!")
  expect({}, 1)
  eq("DevlAgentPasteContext cannot be used with an unnamed buffer", notifications[1].message)

  reset()
  vim.cmd("DevlAgentPasteSelection!")
  expect({}, 1)
  eq("DevlAgentPasteSelection requires a selection or range", notifications[1].message)

  reset()
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { "abcdef", "second", "third" })
  vim.cmd("2,3DevlAgentPasteSelection")
  expect({ paste_call("```\nsecond\nthird\n```") })

  reset()
  vim.cmd("1DevlAgentPasteSelection!")
  expect({ paste_call("```\nabcdef\n```"), focus_call })

  reset()
  feed("gg0lv2l:DevlAgentPasteSelection<CR>")
  expect({ paste_call("```\nbcd\n```") })

  reset()
  feed("gg04lv2h:DevlAgentPasteSelection<CR>")
  expect({ paste_call("```\ncde\n```") })

  reset()
  feed("gg0lvj2l:DevlAgentPasteSelection<CR>")
  expect({ paste_call("```\nbcdef\nseco\n```") })

  reset()
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { "aπ猫z", "tail" })
  feed("gg0lvl:DevlAgentPasteSelection<CR>")
  expect({ paste_call("```\nπ猫\n```") })

  reset()
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { "abcd", "efgh", "ijkl" })
  feed("gg0l<C-v>jl:DevlAgentPasteSelection<CR>")
  expect({ paste_call("```\nbc\nfg\n```") })

  reset()
  feed("ggVj:DevlAgentPasteSelection<CR>")
  expect({ paste_call("```\nabcd\nefgh\n```") })

  reset()
  feed("gg0lvl<D-M->>")
  expect({ paste_call("```\nbc\n```"), focus_call })

  reset()
  vim.o.selection = "exclusive"
  feed("gg0lv2l:DevlAgentPasteSelection<CR>")
  expect({ paste_call("```\nbc\n```") })

  reset()
  local large = string.rep("x", 300000)
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { large })
  vim.cmd("1DevlAgentPasteSelection")
  expect({ paste_call("```\n" .. large .. "\n```") })
end, debug.traceback)

vim.system, vim.notify = original_system, original_notify
vim.o.selection = original_selection
vim.api.nvim_set_current_dir(original_cwd)
vim.fn.delete(temp, "rf")
if not ok then
  error(err)
end
print("Passed " .. checks .. " devl-agent checks and command/keymap registration")
