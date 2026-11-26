-- layer 1: basic read or immutable operations
local M = {}

-- Return project root.
---@param filepath string Path to file or directory.
M.get_project_root = function(filepath)
  assert(type(filepath) == 'string', 'filepath must be a string')
  local dir
  if filepath == '' then
    dir = vim.uv.cwd()
  else
    local abs = vim.fs.abspath(filepath)
    dir = vim.fn.isdirectory(abs) == 1 and abs or vim.fs.dirname(abs)
  end

  local function run(cmd)
    local ok, obj = pcall(function() return vim.system(cmd, { text = true, cwd = dir }):wait() end)
    return (ok and obj and obj.code == 0) and vim.trim(obj.stdout) or ''
  end
  local jj = run { 'jj', 'root' }
  if jj ~= '' then return vim.fs.abspath(jj) end
  local git = run { 'git', 'rev-parse', '--show-toplevel' }
  if git ~= '' then return vim.fs.abspath(git) end
  return dir
end

-- Return projects filepath.
M.projects_filepath = function() return vim.fn.stdpath 'state' .. '/projects.txt' end

-- Return project filepath to configuration.
---@param root_dir string Directory filepath of project.
M.project_filepath = function(root_dir)
  -- print(string.len(root_dir)) -- debug
  -- print(string.byte(root_dir, 1)) -- debug
  local state_dir = vim.fn.stdpath 'state'
  return state_dir .. '/project_' .. vim.fn.sha256(root_dir):sub(1, 16) .. '.txt'
end

-- Return project filepath directly from 16-char projecthash.
---@param projecthash string
M.project_filepath_by_hash = function(projecthash) return vim.fn.stdpath 'state' .. '/project_' .. projecthash .. '.txt' end

M.read_file = function(filepath)
  local file, err = io.open(filepath, 'rb')
  if not file then return nil, err end
  local content = file:read '*all'
  file:close()
  return content, err
end

M.write_file = function(filepath, data)
  vim.fn.mkdir(vim.fs.dirname(filepath), 'p')
  local file, err = io.open(filepath, 'wb')
  if not file then return 1, err end
  file:write(data)
  file:close()
  return 0
end

return M
