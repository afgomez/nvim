vim.pack.add({
  "https://github.com/neovim/nvim-lspconfig",
  "https://github.com/b0o/schemastore.nvim",
})

-- Perform operations when a language server attaches
--
-- Avoid automatic LSP requests with no prefix, at the beginning of a line, or
-- immediately after whitespace. Manual completion remains available via <C-Space>.
function vim.lsp.omnifunc_with_prefix(findstart, base)
  if findstart == 1 then
    local col = vim.fn.col(".") - 1
    local before_cursor = vim.fn.strpart(vim.fn.getline("."), 0, col)
    if before_cursor == "" or vim.fn.matchstr(before_cursor, [[\s$]]) ~= "" then
      return -3
    end
  end

  return vim.lsp.omnifunc(findstart, base)
end

local priority_formatters = { "oxfmt", "stylua" }
local function pick_priority_formatter(bufnr)
  local clients = vim.lsp.get_clients({ bufnr = bufnr, method = "textDocument/formatting" })
  for _, name in ipairs(priority_formatters) do
    for _, client in ipairs(clients) do
      if client.name == name then
        return client.name
      end
    end
  end
end

local format_group = vim.api.nvim_create_augroup("my.lsp.format", {})

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("my.lsp", {}),
  callback = function(ev)
    local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))

    -- Completion sources
    if client:supports_method("textDocument/completion") then
      vim.bo[ev.buf].autocomplete = true
      vim.bo[ev.buf].complete = "o"
      vim.lsp.completion.enable(true, client.id, ev.buf)
      vim.bo[ev.buf].omnifunc = "v:lua.vim.lsp.omnifunc_with_prefix"
    end

    -- Register the save hook once per buffer, however many clients attach.
    local attached_autocommands =
      vim.api.nvim_get_autocmds({ group = format_group, event = "BufWritePre", buffer = ev.buf })
    if #attached_autocommands > 0 then
      return
    end

    -- Auto-format ("lint") on save.
    -- Usually not needed if server supports "textDocument/willSaveWaitUntil".
    if
      not client:supports_method("textDocument/willSaveWaitUntil")
      and client:supports_method("textDocument/formatting")
    then
      vim.api.nvim_create_autocmd("BufWritePre", {
        group = format_group,
        buffer = ev.buf,
        callback = function(e)
          local priority_formatter = pick_priority_formatter(e.buf)
          vim.lsp.buf.format({
            bufnr = ev.buf,
            timeout_ms = 2000,
            filter = priority_formatter and function(c)
              return c.name == priority_formatter
            end or nil,
          })
        end,
      })
    end
  end,
})

-- Specific language server configurations
--

-- Lua
vim.api.nvim_create_autocmd("FileType", {
  pattern = "lua",
  once = true,
  callback = function()
    vim.pack.add({ { src = "https://github.com/folke/lazydev.nvim" } })
    require("lazydev").setup({
      library = { { path = "${3rd}/luv/library", words = { "vim%.uv" } } },
    })
  end,
})

vim.lsp.enable("lua_ls")

vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      formatting = { enabled = false },
      telemetry = { enable = false },
    },
  },
})

vim.lsp.enable({ "lua_ls", "stylua" })

-- Web dev
--
local oxlint_base = assert(loadfile(vim.api.nvim_get_runtime_file("lsp/oxlint.lua", false)[1]))()

vim.lsp.config("oxlint", {
  settings = {
    run = "onSave",
    typeAware = true,
  },
  before_init = function(init_params, config)
    oxlint_base.before_init(init_params, config)
    -- Claude figured out this disables the per-stroke invocation
    -- see https://github.com/oxc-project/oxc/discussions/21317
    if init_params.capabilities.workspace then
      init_params.capabilities.workspace.diagnostics = nil
    end
  end,
})

vim.lsp.config("tsc", {
  settings = {
    ["js/ts"] = {
      preferTypeOnlyAutoImports = true,
      preferGoToSourceDefinition = true,
    },
  },
})

vim.lsp.enable({
  "cssls",
  "html",
  "oxfmt",
  "oxlint",
  "prismals",
  "tailwindcss",
  "tsc",
})

-- JSON/YAML/TOML
--
vim.lsp.config("jsonls", {
  settings = {
    json = {
      schemas = require("schemastore").json.schemas(),
      validate = { enable = true },
    },
  },
})

vim.lsp.config("yamlls", {
  settings = {
    json = {
      schemas = require("schemastore").yaml.schemas(),
      validate = { enable = true },
    },
  },
})

vim.lsp.enable({ "jsonls", "taplo", "yamlls" })

-- Others
--
vim.lsp.enable({
  "bashls",
  "tilt_ls",
})
