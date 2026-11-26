local M = {}

---@param opts table User-command options (range, line1, line2).
---@return string
function M.fenced(opts)
  local start_pos = vim.fn.getpos("'<")
  local end_pos = vim.fn.getpos("'>")
  local lines

  -- Visual ranges carry their character/block boundaries in the visual marks.
  if
    opts.range == 2
    and opts.line1 == math.min(start_pos[2], end_pos[2])
    and opts.line2 == math.max(start_pos[2], end_pos[2])
  then
    lines = vim.fn.getregion(start_pos, end_pos, {
      type = vim.fn.visualmode(),
      exclusive = vim.o.selection == "exclusive",
    })
  else
    -- Explicit line ranges select whole lines.
    lines = vim.api.nvim_buf_get_lines(0, opts.line1 - 1, opts.line2, false)
  end

  return "```\n" .. table.concat(lines, "\n") .. "\n```"
end

return M
