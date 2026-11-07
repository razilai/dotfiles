local ls = require("luasnip")
local s = ls.snippet
local t = ls.text_node
local i = ls.insert_node
local f = ls.function_node
local d = ls.dynamic_node
local sn = ls.snippet_node

----------------------------------------------------------------------
-- 1. TREE-SITTER MATH CHECK
----------------------------------------------------------------------

local function in_math()
  -- Get the node at the cursor
  local node = vim.treesitter.get_node()
  while node do
    if node:type() == "math" then
      return true
    end
    node = node:parent()
  end
  return false
end

----------------------------------------------------------------------
-- 2. HELPER FACTORIES
----------------------------------------------------------------------

-- Math-only snippet (Manual trigger)
local function ms(trig, nodes)
  return s({ trig = trig, condition = in_math, show_condition = in_math }, nodes)
end

-- Math-only autosnippet (Instant trigger)
local function ams(trig, nodes)
  return s(
    { trig = trig, wordTrig = false, snippetType = "autosnippet", condition = in_math, show_condition = in_math },
    nodes
  )
end

local function amsf(trig, target)
  return s(
    { trig = trig, wordTrig = false, snippetType = "autosnippet", condition = in_math, show_condition = in_math },
    { t(target) }
  )
end
-- General snippet (Works everywhere)
local function gs(trig, nodes)
  return s(trig, nodes)
end

-- Auto-general snippet (Instant trigger everywhere)
local function ags(trig, nodes)
  return s({ trig = trig, snippetType = "autosnippet" }, nodes)
end

return {
  ---------------------------------------------------------
  -- GENERAL SNIPPETS (Work anywhere)
  ---------------------------------------------------------
  gs("sec", { t("= "), i(1, "Section Title"), t({ "", "" }), i(0) }),
  gs("ssec", { t("== "), i(1, "Subsection Title"), t({ "", "" }), i(0) }),
  gs("bold", { t("*"), i(1), t("*"), i(0) }),
  gs("ital", { t("_"), i(1), t("_"), i(0) }),
  gs("link", { t('#link("'), i(1, "url"), t('")['), i(2, "text"), t("]") }),
  gs("img", { t('#figure(image("'), i(1, "path"), t('"), caption: ['), i(2, "caption"), t("])") }),

  ags("mk", { t("$"), i(1), t("$"), i(0) }),
  ags("dm", { t({ "$", "" }), i(1), t({ "", "$" }), i(0) }),

  ---------------------------------------------------------
  -- MATH-ONLY SNIPPETS (Manual trigger inside $...$)
  ---------------------------------------------------------

  ams("pw", { t("^("), i(1), t(") "), i(0) }),
  ams("pd", { t("_("), i(1), t(") "), i(0) }),
  ams("frac", { t("("), i(1, "num"), t(") / ("), i(2, "den"), t(")") }),
  ams("sr", { t("sqrt("), i(1), t(")") }),
  ams("lim", { t("lim_("), i(1, "n"), t(" -> "), i(2, "infinity"), t(") ") }),
  ams("sum", { t("sum_("), i(1, "i=1"), t(")^("), i(2, "n"), t(") ") }),
  ams("prod", { t("product_("), i(1, "i=1"), t(")^("), i(2, "n"), t(") ") }),
  ams("int", { t("integral_("), i(1, "a"), t(")^("), i(2, "b"), t(") "), i(3), t(" dif "), i(4, "x ") }),

  amsf("to", "arrow "),
  amsf("gets", "arrow.l "),
  amsf("iff", "arrow.l.r.double"),
  amsf("maps", "arrow.r.bar"),
  amsf("implies", "arrow.double "),
  amsf("neq", "!= "),

  -- Set Theory

  amsf("sub=", "subset.eq "),
  amsf("sup=", "supset.eq "),
  amsf("empty", "nothing"),
  ams("set", { t("{ "), i(1), t(" }"), i(0) }),
  -- Greek Letters
  amsf("@a", "alpha"),
  amsf("@b", "beta"),
  amsf("@g", "gamma"),
  amsf("@d", "delta"),
  amsf("@e", "epsilon"),
  amsf("@t", "theta"),
  amsf("@l", "lambda"),
  amsf("@m", "mu"),
  amsf("@r", "rho"),
  amsf("@p", "phi"),
  amsf("@D", "Delta"),
  amsf("@T", "Theta"),
  amsf("@S", "Sigma"),
  amsf("@P", "Phi"),

  -- Common Symbols
  amsf("inf", "infinity"),
  amsf("set", "subset "),
  amsf("inn", "in "),
}
