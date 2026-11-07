return {
  "L3MON4D3/LuaSnip",
  -- 1. Add global configuration options here
  opts = {
    enable_autosnippets = true,
  },
  -- This keeps your keybindings empty (standard if you use blink.cmp or nvim-cmp)
  keys = function()
    return {}
  end,
  config = function(plugin, opts)
    -- 2. This runs the setup using the opts we defined above
    require("luasnip").setup(opts)

    -- 3. Load Lua-style snippets from ~/.config/nvim/lua/snippets/
    require("luasnip.loaders.from_lua").lazy_load({
      paths = { "./lua/snippets" },
    })
    -- 4. (Optional) Load VSCode-style JSON snippets from ~/.config/nvim/snippets/
    require("luasnip.loaders.from_vscode").lazy_load({
      paths = { "./snippets" },
    })
  end,
}
