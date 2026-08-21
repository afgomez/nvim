vim.pack.add({ "https://github.com/nvim-treesitter/nvim-treesitter" })

-- (The following was vibecoded)
--
-- We could install all parsers at once with the following
--
--     require("nvim-treesitter").install("unstable", { max_jobs = 4 })
--
-- ...but that makes the very first load very heavy and installs a lot of
-- parsers that I'll never use.
--
-- What we do instead is when we enter a buffer, check if there is a parser
-- that can be installed for the particular file type, and install it.

-- languages we've already tried this session, so a failure doesn't retry forever
local attempted = {} ---@type table<string, true>

local available ---@type table<string, true>?
local function is_available(lang)
  if not available then
    available = {}
    -- fires `User TSUpdate` once, so custom parsers registered there are included
    for _, l in ipairs(require("nvim-treesitter.config").get_available()) do
      available[l] = true
    end
  end
  return available[lang] ~= nil
end

local function enable(buf, lang)
  if not vim.api.nvim_buf_is_valid(buf) then
    return
  end

  vim.treesitter.start(buf, lang)
  if vim.treesitter.query.get(lang, "folds") and vim.api.nvim_get_current_buf() == buf then
    vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
    vim.wo[0][0].foldmethod = "expr"
  end

  if vim.treesitter.query.get(lang, "indents") then
    vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end
end

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("ts_enable", {}),
  callback = function(args)
    local buf = args.buf
    local lang = vim.treesitter.language.get_lang(args.match)
    if not lang then
      return
    end

    if vim.treesitter.language.add(lang) then
      enable(buf, lang)
      return
    end

    if attempted[lang] or not is_available(lang) then
      return
    end
    attempted[lang] = true

    require("nvim-treesitter").install(lang):await(function(err)
      vim.schedule(function()
        if not err and vim.treesitter.language.add(lang) then
          enable(buf, lang)
        end
      end)
    end)
  end,
})
