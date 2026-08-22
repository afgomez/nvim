vim.pack.add({
  "https://github.com/neovim/nvim-lspconfig",
  "https://github.com/b0o/schemastore.nvim",
})

-- Perform operations when a language server attaches
--
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("my.lsp", {}),
  callback = function(ev)
    local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))

    -- Completion sources
    if client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, client.id, ev.buf)
    end

    -- Auto-format ("lint") on save.
    -- Usually not needed if server supports "textDocument/willSaveWaitUntil".
    if
        not client:supports_method("textDocument/willSaveWaitUntil")
        and client:supports_method("textDocument/formatting")
    then
      vim.api.nvim_create_autocmd("BufWritePre", {
        group = vim.api.nvim_create_augroup("my.lsp", { clear = false }),
        buffer = ev.buf,
        callback = function()
          vim.lsp.buf.format({ bufnr = ev.buf, id = client.id, timeout_ms = 2000 })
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
vim.lsp.config("cssls", {
  init_options = {
    provideFormatter = false,
  },
})

vim.lsp.config("html", {
  init_options = {
    provideFormatter = false,
  },
})

vim.lsp.config("tsc", {
  settings = {
    ["js/ts"] = {
      format = { enable = false },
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
  "tailwindcss",
  "tsc",
})

-- JSON/YAML/TOML
--
vim.lsp.config("jsonls", {
  init_options = { provideFormatter = false },
  settings = {
    json = {
      schemas = require("schemastore").json.schemas(),
      validate = { enable = true },
    },
  },
})

vim.lsp.config("yamlls", {
  init_options = { provideFormatter = false },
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
