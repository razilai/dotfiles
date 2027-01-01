local M = {}

local modes = {
  n = "NORMAL",
  no = "OP-PENDING",
  nov = "OP-PENDING",
  noV = "OP-PENDING",
  ["no\22"] = "OP-PENDING",
  niI = "NORMAL",
  niR = "NORMAL",
  niV = "NORMAL",
  nt = "NORMAL",
  v = "VISUAL",
  vs = "VISUAL",
  V = "V-LINE",
  Vs = "V-LINE",
  ["\22"] = "V-BLOCK",
  ["\22s"] = "V-BLOCK",
  s = "SELECT",
  S = "S-LINE",
  ["\19"] = "S-BLOCK",
  i = "INSERT",
  ic = "INSERT",
  ix = "INSERT",
  R = "REPLACE",
  Rc = "REPLACE",
  Rx = "REPLACE",
  Rv = "V-REPLACE",
  c = "COMMAND",
  cv = "EX",
  ce = "EX",
  r = "PROMPT",
  rm = "MORE",
  ["r?"] = "CONFIRM",
  ["!"] = "SHELL",
  t = "TERMINAL",
}

local function escape(str)
  return (str:gsub("%%", "%%%%"))
end

local function diagnostics_segment()
  if not vim.diagnostic.is_enabled({ bufnr = 0 }) then
    return ""
  end
  local counts = vim.diagnostic.count(0)
  local parts = {}
  local sev = vim.diagnostic.severity
  if counts[sev.ERROR] and counts[sev.ERROR] > 0 then
    table.insert(parts, "%#DiagnosticError#E:" .. counts[sev.ERROR] .. "%*")
  end
  if counts[sev.WARN] and counts[sev.WARN] > 0 then
    table.insert(parts, "%#DiagnosticWarn#W:" .. counts[sev.WARN] .. "%*")
  end
  if counts[sev.INFO] and counts[sev.INFO] > 0 then
    table.insert(parts, "%#DiagnosticInfo#I:" .. counts[sev.INFO] .. "%*")
  end
  if counts[sev.HINT] and counts[sev.HINT] > 0 then
    table.insert(parts, "%#DiagnosticHint#H:" .. counts[sev.HINT] .. "%*")
  end
  if #parts == 0 then
    return ""
  end
  return " " .. table.concat(parts, " ")
end

local function python_env_segment()
  if vim.bo.filetype ~= "python" then
    return ""
  end
  local env = vim.b.python_env
  if not env or not env.label then
    return ""
  end
  return "󰌠 " .. escape(env.label) .. " │ "
end

function M.render()
  local mode = modes[vim.api.nvim_get_mode().mode] or vim.api.nvim_get_mode().mode
  local ft = vim.bo.filetype ~= "" and escape(vim.bo.filetype) or "plain"

  return table.concat({
    " ",
    mode,
    " │ %f%m%r",
    diagnostics_segment(),
    "%=",
    python_env_segment(),
    ft,
    " │ %p%% │ %l:%c ",
  })
end

vim.opt.statusline = "%{%v:lua.require('config.statusline').render()%}"

return M
