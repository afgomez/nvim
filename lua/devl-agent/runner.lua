local M = {}

local function notify_failure(action, result)
  local message = vim.trim(result.stderr or "")
  if message == "" then
    message = "exit code " .. result.code
  end

  vim.schedule(function()
    vim.notify("devl-agent " .. action .. " failed: " .. message, vim.log.levels.ERROR)
  end)
end

local function run(args, on_success, stdin)
  local ok, result = pcall(vim.system, args, { text = true, stdin = stdin }, function(result)
    if result.code ~= 0 then
      notify_failure(args[2], result)
    elseif on_success then
      vim.schedule(on_success)
    end
  end)
  if not ok then
    notify_failure(args[2], { code = -1, stderr = tostring(result) })
  end
end

function M.paste(text, on_success)
  run({ "devl-agent", "paste" }, on_success, text)
end

function M.focus()
  run({ "devl-agent", "focus" })
end

return M
