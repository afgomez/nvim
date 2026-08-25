local M = {}

local function notify_failure(result)
  local message = vim.trim(result.stderr or "")
  if message == "" then
    message = "exit code " .. result.code
  end

  vim.schedule(function()
    vim.notify("pi-remote append failed: " .. message, vim.log.levels.ERROR)
  end)
end

function M.append(reference, on_success)
  vim.system({ "pi-remote", "append", reference }, { text = true }, function(result)
    if result.code ~= 0 then
      notify_failure(result)
    elseif on_success then
      vim.schedule(on_success)
    end
  end)
end

return M
