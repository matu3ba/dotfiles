-- layer 4: interpreting json
-- use cases of project plugins
-- * root + workspaces
-- * env + vars
-- * exec, tasks + launching
-- * ui, ux, state persistence

-- example project payload
-- {"opt_ns":"opt_namespace:name", ..}
-- {"opt_ns":"opt_namespace:name", "ty":"cmd", ..}
-- {"kind": "Task", "metadata": {"name": "deploy"}, "spec": {"exec": "kubectl apply", "env": ["prod"]}}

local bu3 = require 'buf3_payload'
local term_bufs = {} ---@type table<string, integer>

local M = {}

---@type table<string, fun(payload: table, key?: string): integer, string?>
local handlers = {
  file = function(payload)
    if type(payload.path) ~= 'string' or payload.path == '' then return 1, 'error: Missing "path" for ty="file".' end
    vim.cmd.edit(vim.fn.fnameescape(payload.path))
    return 0
  end,

  cmd = function(payload, key)
    local existing_buf = term_bufs[key]
    if existing_buf and vim.api.nvim_buf_is_valid(existing_buf) then
      local chan = vim.bo[existing_buf].channel
      if chan and vim.fn.jobwait({ chan }, 0)[1] == -1 then
        vim.api.nvim_set_current_buf(existing_buf)
        return 0
      end
    end

    local cmd = payload.cmd
    if cmd == nil or cmd == '' then
      cmd = { vim.o.shell }
    elseif type(cmd) ~= 'string' and type(cmd) ~= 'table' then
      return 1, 'error: Invalid "cmd" for ty="cmd".'
    end

    if payload.cwd ~= nil and type(payload.cwd) ~= 'string' then return 1, 'error: Invalid "cwd" for ty="cmd".' end

    local buf = vim.api.nvim_create_buf(true, false)
    vim.api.nvim_set_current_buf(buf)
    assert(type(cmd) == 'string' or type(cmd) == 'table')
    ---@type string|string[]
    local exec_cmd = cmd
    local job_id = vim.fn.jobstart(exec_cmd, { term = true, cwd = payload.cwd })
    if job_id <= 0 then
      vim.api.nvim_buf_delete(buf, { force = true })
      return 1, 'error: Failed to start terminal job.'
    end

    term_bufs[key] = buf
    return 0
  end,
}

---@param projecthash string
---@param line_number integer 1-based line_number (e.g. 1..6 = files, 7..12 = cmds)
---@return integer status (0 = ok, 1 = handler/exec error, 2 = invalid payload, 3 = unknown ty)
---@return string? err
M.exec = function(projecthash, line_number)
  local payload, err = bu3.get_payload(projecthash, line_number)
  if not payload then return 1, err or 'error: Empty slot.' end
  if type(payload) ~= 'table' or type(payload.ty) ~= 'string' or payload.ty == '' then return 2, 'error: Invalid payload or missing "ty".' end
  local handler = handlers[payload.ty]
  if not handler then return 3, 'error: Unknown ty: ' .. payload.ty end
  return handler(payload, projecthash .. ':' .. line_number)
end

return M
