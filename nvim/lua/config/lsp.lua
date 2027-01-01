local M = {}

-- Map native lsp/<name>.lua server names to their executable binaries
M.servers = {
  bashls = "bash-language-server",
  lua_ls = "lua-language-server",
  marksman = "marksman",
  pyright = "pyright-langserver",
  ruff = "ruff",
  tinymist = "tinymist",
  yamlls = "yaml-language-server",
}

-- Map Mason package names to native lsp/<name>.lua server names
M.mason_to_server = {
  ["bash-language-server"] = "bashls",
  ["lua-language-server"] = "lua_ls",
  ["marksman"] = "marksman",
  ["pyright"] = "pyright",
  ["ruff"] = "ruff",
  ["tinymist"] = "tinymist",
  ["yaml-language-server"] = "yamlls",
}

-- Static blink.cmp-compatible completion capabilities so blink.cmp stays deferred until InsertEnter
local capabilities = vim.tbl_deep_extend("force", vim.lsp.protocol.make_client_capabilities(), {
  textDocument = {
    completion = {
      completionItem = {
        snippetSupport = true,
        commitCharactersSupport = false,
        documentationFormat = { "markdown", "plaintext" },
        deprecatedSupport = true,
        preselectSupport = false,
        tagSupport = { valueSet = { 1 } },
        insertReplaceSupport = true,
        resolveSupport = {
          properties = {
            "documentation",
            "detail",
            "additionalTextEdits",
            "command",
            "data",
          },
        },
        insertTextModeSupport = {
          valueSet = { 1 },
        },
        labelDetailsSupport = true,
      },
      completionList = {
        itemDefaults = {
          "commitCharacters",
          "editRange",
          "insertTextFormat",
          "insertTextMode",
          "data",
        },
      },
      contextSupport = true,
      insertTextMode = 1,
    },
  },
})

vim.lsp.config("*", {
  capabilities = capabilities,
})

-- Enable only servers whose executables are currently installed (graceful degradation)
for server, bin in pairs(M.servers) do
  if vim.fn.executable(bin) == 1 then
    vim.lsp.enable(server)
  end
end

-- Buffer-local LSP keymaps on attach
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("nvim_min_lsp_attach", { clear = true }),
  callback = function(event)
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if client and client.name == "ruff" then
      client.server_capabilities.hoverProvider = false
    end

    local function map(mode, lhs, rhs, desc, extra)
      local opts = vim.tbl_extend("force", { buffer = event.buf, desc = desc }, extra or {})
      vim.keymap.set(mode, lhs, rhs, opts)
    end

    map("n", "gd", function() Snacks.picker.lsp_definitions() end, "Go to definition")
    map("n", "gr", function() Snacks.picker.lsp_references() end, "References", { nowait = true })
    map("n", "gI", function() Snacks.picker.lsp_implementations() end, "Go to implementation")
    map("n", "gy", function() Snacks.picker.lsp_type_definitions() end, "Go to type definition")
    map("n", "K", vim.lsp.buf.hover, "Hover documentation")
    map("n", "<leader>cr", vim.lsp.buf.rename, "Rename symbol")
    map({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, "Code action")
  end,
})

return M
