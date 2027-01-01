local M = {}

local function exists_file(path)
  local stat = vim.uv.fs_stat(path)
  return stat ~= nil and stat.type == "file"
end

local function is_executable(path)
  return path ~= nil and path ~= "" and vim.fn.executable(path) == 1
end

--- Resolve the Python environment for a directory by walking upward.
--- Priority:
---   1. Nearest project env: `.venv/bin/python` (uv) or `.pixi/envs/default/bin/python` (pixi)
---      (if both exist in the same dir, prefer pixi when `pixi.toml` exists and `uv.lock` does not)
---   2. Active shell env: `$VIRTUAL_ENV/bin/python`, then `$CONDA_PREFIX/bin/python`
---   3. System fallback: `python3` or `python`
---@param start_dir? string
---@return { python: string, kind: string, label: string, root: string? }
function M.resolve(start_dir)
  local dir = start_dir
  if not dir or dir == "" then
    dir = vim.uv.cwd()
  end

  local stat = dir and vim.uv.fs_stat(dir)
  if stat and stat.type ~= "directory" then
    dir = vim.fs.dirname(dir)
  end

  if dir and dir ~= "" then
    dir = vim.fs.normalize(dir)
    while dir and dir ~= "" do
      local venv_py = dir .. "/.venv/bin/python"
      local pixi_py = dir .. "/.pixi/envs/default/bin/python"
      local has_venv = is_executable(venv_py)
      local has_pixi = is_executable(pixi_py)

      if has_venv and has_pixi then
        local has_pixi_toml = exists_file(dir .. "/pixi.toml")
        local has_uv_lock = exists_file(dir .. "/uv.lock")
        if has_pixi_toml and not has_uv_lock then
          return { python = pixi_py, kind = "pixi", label = "pixi:default", root = dir }
        end
        return { python = venv_py, kind = "uv", label = ".venv", root = dir }
      elseif has_venv then
        return { python = venv_py, kind = "uv", label = ".venv", root = dir }
      elseif has_pixi then
        return { python = pixi_py, kind = "pixi", label = "pixi:default", root = dir }
      end

      local parent = vim.fs.dirname(dir)
      if not parent or parent == dir then
        break
      end
      dir = parent
    end
  end

  -- Active shell virtual environment
  local virtual_env = vim.env.VIRTUAL_ENV
  if virtual_env and virtual_env ~= "" then
    local py = vim.fs.normalize(virtual_env) .. "/bin/python"
    if is_executable(py) then
      return {
        python = py,
        kind = "venv",
        label = "venv:" .. vim.fs.basename(vim.fs.normalize(virtual_env)),
        root = vim.fs.normalize(virtual_env),
      }
    end
  end

  -- Active shell conda environment
  local conda_prefix = vim.env.CONDA_PREFIX
  if conda_prefix and conda_prefix ~= "" then
    local py = vim.fs.normalize(conda_prefix) .. "/bin/python"
    if is_executable(py) then
      return {
        python = py,
        kind = "conda",
        label = "conda:" .. vim.fs.basename(vim.fs.normalize(conda_prefix)),
        root = vim.fs.normalize(conda_prefix),
      }
    end
  end

  -- System fallback
  local sys_py = vim.fn.exepath("python3")
  if sys_py == "" then
    sys_py = vim.fn.exepath("python")
  end
  return {
    python = sys_py ~= "" and sys_py or "python3",
    kind = "system",
    label = "system",
    root = nil,
  }
end

--- Resolve the Python environment for a buffer (defaults to current buffer).
---@param bufnr? integer
---@return { python: string, kind: string, label: string, root: string? }
function M.resolve_buf(bufnr)
  bufnr = (bufnr == nil or bufnr == 0) and vim.api.nvim_get_current_buf() or bufnr
  local name = vim.api.nvim_buf_get_name(bufnr)
  local start_dir = (name ~= "" and vim.fs.dirname(name)) or vim.uv.cwd()
  return M.resolve(start_dir)
end

--- Resolve and cache the Python environment on `vim.b[bufnr].python_env`.
---@param bufnr? integer
---@return { python: string, kind: string, label: string, root: string? }
function M.update_buf(bufnr)
  bufnr = (bufnr == nil or bufnr == 0) and vim.api.nvim_get_current_buf() or bufnr
  local env = M.resolve_buf(bufnr)
  vim.b[bufnr].python_env = env
  return env
end

return M
