local M = {}

local ZIG_EFM = table.concat({
  '%f:%l:%c: %trror: %m',
  '%f:%l:%c: %tarning: %m',
  '%-G%.%#',
}, ',')

local ns = nil ---@type integer?
local augroup = nil ---@type integer?
local flush_timer = nil ---@type uv.uv_timer_t?
local proc = nil ---@type vim.SystemObj?
local last_float_ctx = nil ---@type { winid: integer, bufnr: integer, lnum: integer }?

local lines_by_step = {} ---@type table<string, string[]>
local notes_by_step = {} ---@type table<string, table<integer, string[]>>
local step_order = {} ---@type string[]
local current_step = 'zig-build'
local pending_remap = nil ---@type { step: string, idx: integer, orig_line: string, severity: string, msg: string, short_loc: string }?

local function reset_cycle()
  lines_by_step = {}
  notes_by_step = {}
  step_order = {}
  current_step = 'zig-build'
  pending_remap = nil
end

M.reset = function()
  if augroup then
    vim.api.nvim_del_augroup_by_id(augroup)
    augroup = nil
  end
  if proc then
    proc:kill 'sigterm'
    proc = nil
  end
  if flush_timer then
    flush_timer:stop()
    if not flush_timer:is_closing() then flush_timer:close() end
    flush_timer = nil
  end
  last_float_ctx = nil
  reset_cycle()
  if ns then
    vim.diagnostic.reset(ns)
    ns = nil
  end
end

---@param path string
---@return boolean
local function is_project_file(path)
  local abs = vim.fs.normalize(vim.fn.fnamemodify(path, ':p'))
  local cwd = vim.fs.normalize(vim.fn.getcwd())
  return abs == cwd or abs:sub(1, #cwd + 1) == cwd .. '/'
end

M.stop = M.reset

--- Extracts the standard/version tag from Zig's step line:
--- "+- compile exe cpp26 common debug x86_64-macos 4 errors" -> "cpp26"
---@param step string
---@return string
local function extract_tag(step) return step:match '^compile%s+%S+%s+(%S+)' or step end

---@param steps_lines table<string, string[]>
---@param order string[]
---@param steps_notes? table<string, table<integer, string[]>>
---@return table<integer, vim.Diagnostic[]>
M.parse_steps = function(steps_lines, order, steps_notes)
  local diags_by_buf = {} ---@type table<integer, vim.Diagnostic[]>
  local unique_diag = {} ---@type table<string, vim.Diagnostic>
  local seen_tags = {} ---@type table<string, table<string, boolean>>
  local diag_tags = {} ---@type table<vim.Diagnostic, string[]>
  local seen_notes = {} ---@type table<string, table<string, boolean>>

  for _, step in ipairs(order) do
    local lines = steps_lines[step]
    if lines and #lines > 0 then
      local tag = extract_tag(step)
      local qf = vim.fn.getqflist { lines = lines, efm = ZIG_EFM }
      assert(qf.items)
      local diags = vim.diagnostic.fromqflist(qf.items)
      local step_notes = steps_notes and steps_notes[step] or nil

      for idx, d in ipairs(diags) do
        if d.bufnr and d.bufnr > 0 then
          local key = string.format('%d:%d:%d:%d:%s', d.bufnr, d.lnum, d.col, d.severity, d.message)
          local notes = step_notes and step_notes[idx] or nil
          local existing = unique_diag[key]
          if existing then
            if not seen_tags[key][tag] then
              seen_tags[key][tag] = true
              table.insert(diag_tags[existing], tag)
            end
            if notes then
              existing.user_data = existing.user_data or { notes = {} }
              for _, n in ipairs(notes) do
                if not seen_notes[key][n] then
                  seen_notes[key][n] = true
                  table.insert(existing.user_data.notes, n)
                end
              end
            end
          else
            unique_diag[key] = d
            seen_tags[key] = { [tag] = true }
            diag_tags[d] = { tag }
            seen_notes[key] = {}
            if notes then
              d.user_data = { notes = {} }
              for _, n in ipairs(notes) do
                if not seen_notes[key][n] then
                  seen_notes[key][n] = true
                  table.insert(d.user_data.notes, n)
                end
              end
            end
            diags_by_buf[d.bufnr] = diags_by_buf[d.bufnr] or {}
            table.insert(diags_by_buf[d.bufnr], d)
          end
        end
      end
    end
  end

  for d, tags in pairs(diag_tags) do
    d.source = table.concat(tags, ', ')
  end

  return diags_by_buf
end

local function flush()
  if not ns then return end

  local diags_by_buf = M.parse_steps(lines_by_step, step_order, notes_by_step)
  vim.diagnostic.reset(ns)

  for bufnr, diags in pairs(diags_by_buf) do
    if vim.api.nvim_buf_is_valid(bufnr) then vim.diagnostic.set(ns, bufnr, diags) end
  end
end

local function schedule_flush()
  if flush_timer then flush_timer:start(80, 0, vim.schedule_wrap(flush)) end
end

---@param line string
M.handle_line = function(line)
  -- if line:match '^[^:]+:%d+:%d+: error:' or line:match '^[^:]+:%d+:%d+: warning:' then
  local file, lnum, col, severity, msg = line:match '^([^:]+):(%d+):(%d+): ([^:]+): (.+)$'
  if file and (severity == 'error' or severity == 'warning') then
    if not lines_by_step[current_step] then
      lines_by_step[current_step] = {}
      notes_by_step[current_step] = {}
      table.insert(step_order, current_step)
    end
    table.insert(lines_by_step[current_step], line)
    local idx = #lines_by_step[current_step]
    if is_project_file(file) then
      pending_remap = nil
    else
      ---@diagnostic disable-next-line: assign-type-mismatch
      pending_remap = {
        step = current_step,
        idx = idx,
        orig_line = line,
        severity = severity,
        msg = msg,
        short_loc = string.format('%s:%s:%s', vim.fn.fnamemodify(file, ':t'), lnum, col),
      }
    end
    schedule_flush()
    return
  end

  -- if line:match '^[^:]+:%d+:%d+: note:' then
  if file and severity == 'note' then
    local step_lines = lines_by_step[current_step]
    if step_lines and #step_lines > 0 then
      local diag_idx = #step_lines
      notes_by_step[current_step][diag_idx] = notes_by_step[current_step][diag_idx] or {}
      if pending_remap and pending_remap.step == current_step and pending_remap.idx == diag_idx and is_project_file(file) then
        step_lines[diag_idx] = string.format('%s:%s:%s: %s: %s (%s)', file, lnum, col, pending_remap.severity, pending_remap.msg, pending_remap.short_loc)
        table.insert(notes_by_step[current_step][diag_idx], pending_remap.orig_line)
        pending_remap = nil
      end
      table.insert(notes_by_step[current_step][diag_idx], line)
      schedule_flush()
    end
    return
  end

  local step_header = line:match '^%+-%s+(.+)$' or line:match '^(.+): error:'
  if step_header and step_header ~= 'error' then current_step = step_header end
end

---@param bufnr integer
---@param diags vim.Diagnostic[]
---@return string
local function format_diags(bufnr, diags)
  local fname = vim.api.nvim_buf_get_name(bufnr)
  local out = {} ---@type string[]
  for i, d in ipairs(diags) do
    local entry = string.format('[%d] %s:%d:%d [%s]\n%s', i, fname, d.lnum + 1, d.col + 1, d.source or '', d.message)
    local notes = d.user_data and d.user_data.notes
    if notes and #notes > 0 then entry = entry .. '\n  ' .. table.concat(notes, '\n  ') end
    out[i] = entry
  end
  return table.concat(out, '\n\n')
end

---@param line1? integer 1-indexed start line
---@param line2? integer 1-indexed end line
---@return string
M.get_full_diagnostics = function(line1, line2)
  if not ns then return '' end

  local cur_win = vim.api.nvim_get_current_win()
  if vim.api.nvim_win_get_config(cur_win).relative ~= '' and last_float_ctx and vim.api.nvim_buf_is_valid(last_float_ctx.bufnr) then
    local diags = vim.diagnostic.get(last_float_ctx.bufnr, { namespace = ns, lnum = last_float_ctx.lnum })
    local idx = tonumber(vim.api.nvim_get_current_line():match '^%s*(%d+)%.')
    if idx and diags[idx] then return format_diags(last_float_ctx.bufnr, { diags[idx] }) end
    return format_diags(last_float_ctx.bufnr, diags)
  end

  local bufnr = vim.api.nvim_get_current_buf()
  local mode = vim.fn.mode()
  local r1, r2 = line1, line2
  if not (r1 and r2 and r1 ~= r2) and (mode == 'v' or mode == 'V' or mode == '\22') then
    r1, r2 = vim.fn.line 'v', vim.fn.line '.'
  end

  if r1 and r2 and r1 ~= r2 then
    local s, e = math.min(r1, r2) - 1, math.max(r1, r2) - 1
    local filtered = {} ---@type vim.Diagnostic[]
    for _, d in ipairs(vim.diagnostic.get(bufnr, { namespace = ns })) do
      if d.lnum >= s and d.lnum <= e then table.insert(filtered, d) end
    end
    return format_diags(bufnr, filtered)
  end

  local lnum = (r1 and (r1 - 1)) or (vim.api.nvim_win_get_cursor(cur_win)[1] - 1)
  local diags = vim.diagnostic.get(bufnr, { namespace = ns, lnum = lnum })
  return format_diags(bufnr, diags)
end

---@param line1? integer
---@param line2? integer
M.err_explain = function(line1, line2)
  local text = M.get_full_diagnostics(line1, line2)
  if text == '' then return end
  local lines = vim.split(text, '\n', { plain = true })
  local opts = { border = 'rounded', focusable = true, focus = true, focus_id = 'zig_err_explain', close_events = {} }
  local is_float = vim.api.nvim_win_get_config(0).relative ~= ''

  if is_float and last_float_ctx and vim.api.nvim_win_is_valid(last_float_ctx.winid) then
    vim.api.nvim_win_call(last_float_ctx.winid, function() vim.lsp.util.open_floating_preview(lines, 'text', opts) end)
  else
    vim.lsp.util.open_floating_preview(lines, 'text', opts)
  end
end

---@param extra_args? string[]|string
M.start = function(extra_args)
  M.reset()

  ns = vim.api.nvim_create_namespace 'zig_build_watch'
  flush_timer = vim.uv.new_timer()
  augroup = vim.api.nvim_create_augroup('ZigBuildWatch', { clear = true })

  vim.api.nvim_create_autocmd('BufWritePost', {
    group = augroup,
    pattern = { '*.c', '*.cpp', '*.cc', '*.cxx', '*.h', '*.hpp', '*.zig', 'build.zig' },
    callback = function()
      reset_cycle()
      schedule_flush()
    end,
  })
  vim.api.nvim_create_autocmd('WinEnter', {
    group = augroup,
    callback = function()
      local win = vim.api.nvim_get_current_win()
      if vim.api.nvim_win_get_config(win).relative ~= '' then
        local prev = vim.fn.win_getid(vim.fn.winnr '#')
        if prev > 0 and vim.api.nvim_win_is_valid(prev) and vim.api.nvim_win_get_config(prev).relative == '' then
          if type(prev) == 'number' and vim.api.nvim_win_is_valid(prev) then
            last_float_ctx = {
              winid = prev,
              bufnr = vim.api.nvim_win_get_buf(prev) --[[@as integer]],
              lnum = math.floor(vim.api.nvim_win_get_cursor(prev)[1] - 1),
            }
          end
        end
      end
    end,
  })

  local cmd = { 'zig', 'build', 'test', '--watch', '--color', 'off', '--summary', 'none' }
  if type(extra_args) == 'string' and extra_args ~= '' then
    vim.list_extend(cmd, vim.split(extra_args, '%s+', { trimempty = true }))
  elseif type(extra_args) == 'table' then
    vim.list_extend(cmd, extra_args)
  end

  local function make_reader()
    local buf = ''
    return function(_, data)
      if not data then return end
      buf = buf .. data
      while true do
        local nl = buf:find('\n', 1, true)
        if not nl then break end
        local line = buf:sub(1, nl - 1):gsub('\r$', '')
        buf = buf:sub(nl + 1)
        vim.schedule(function() M.handle_line(line) end)
      end
    end
  end

  proc = vim.system(cmd, {
    text = true,
    stdout = make_reader(),
    stderr = make_reader(),
  }, function()
    vim.schedule(function() proc = nil end)
  end)
end

local cache = { mtime = nil, items = {} }

local function get_zig_build_completions()
  local build_file = vim.fn.getcwd() .. '/build.zig'
  local stat = vim.uv.fs_stat(build_file)
  if not stat then return {} end

  if cache.mtime == stat.mtime.sec then return cache.items end

  local res = vim.system({ 'zig', 'build', '--help' }, { text = true }):wait()
  if res.code ~= 0 or not res.stdout then return {} end

  local items = {}
  for line in res.stdout:gmatch '[^\r\n]+' do
    local flag = line:match '^%s+(-D[%w_-]+=?)'
    if flag then table.insert(items, flag) end
  end

  cache.mtime = stat.mtime.sec
  cache.items = items
  return items
end

vim.api.nvim_create_user_command('ZigBuildWatchStart', function(opts) M.start(opts.args) end, {
  nargs = '*',
  complete = function(arglead)
    return vim.tbl_filter(function(item) return vim.startswith(item, arglead) end, get_zig_build_completions())
  end,
})

vim.api.nvim_create_user_command('ZigBuildWatchStop', function() M.stop() end, {})

vim.api.nvim_create_user_command('ErrExplain', function(opts)
  if opts.range == 2 then
    M.err_explain(opts.line1, opts.line2)
  else
    M.err_explain()
  end
end, { range = true })

M.err_close = function()
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.api.nvim_win_get_config(win).relative ~= '' then vim.api.nvim_win_close(win, false) end
  end
end

vim.api.nvim_create_user_command('ErrClose', M.err_close, {})

return M
