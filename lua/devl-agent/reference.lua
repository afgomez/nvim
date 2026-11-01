local M = {}

local function relative_buffer_path(bufnr)
  local filename = vim.api.nvim_buf_get_name(bufnr)
  if filename == "" then
    return nil, "DevlAgentPasteContext cannot be used with an unnamed buffer"
  end

  return vim.fn.fnamemodify(filename, ":."), nil
end

local function format_path(path)
  if path:find("%s") then
    return '"' .. path .. '"'
  end

  return path
end

---@param bufnr number
---@param start_line? number
---@param end_line? number
---@return string?, string?
function M.for_buffer(bufnr, start_line, end_line)
  local path, err = relative_buffer_path(bufnr)
  if not path then
    return nil, err
  end

  local location = ""
  if start_line then
    location = ":" .. start_line
    if end_line and end_line ~= start_line then
      location = location .. "-" .. end_line
    end
  end

  -- Keep the @ and trailing space outside the optional path quotes.
  return "@" .. format_path(path) .. location .. " ", nil
end

return M
