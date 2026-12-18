-- Tested with
-- how to better setup luarocks with luajit without yet another plugin

--=luarocks
--=tooling
--=basics
--=access_local_vars

--=luarocks
-- luarocks config lua_version 5.1
--writes to $HOME/.luarocks
--and $HOME/.luarocks/config-5.1.lua
--Possible error: /usr/bin/lua5.1: Directory or File not found

--=tooling
-- luax - lua repl https://github.com/CDSoft/luax
-- tracing luajit https://www.polarsignals.com/blog/posts/2024/11/13/lua-unwinding

--=basics
-- indices are 1-based
local table_str = {
  [-1] = 't-1', -- ipair does not iterate over this
  [0] = 't0', -- ipair does not iterate over this
  [1] = 't1',
  [2] = 't2',
}

local simplertable_str_alt = { 't1', 't2' }

local table_int = {
  [-1] = -1, -- ipair does not iterate over this
  [0] = 1, -- ipair does not iterate over this
  [1] = 2,
  [2] = 3,
}
local simplertable_int_alt = { 1, 2 }

local function pair_ipair_difference()
  -- deterministic by numeric magnitude,
  -- starts at 1 ignoring non-numeric values and stops on any gap
  for key, value in ipairs(table_str) do
    vim.print(key, value)
  end
  -- associative tables with keys preserved but order unspecified
  for key, value in pairs(table_str) do
    vim.print(key, value)
  end
end

local function reference()
  local _ = table_str
  local _ = table_int
  local _ = simplertable_str_alt
  local _ = simplertable_int_alt

  local _ = pair_ipair_difference
end

local _ = reference

local function table_access()
  -- SHENANIGAN unpack is inconsistently depending on where you use it
  -- in { unpack(table1) } it behaves expected, but with multiple values in table
  -- it only selects the first value, ie { unpack(table1), bruh1, bruh2 } is weird

  -- bin = { "wsl.exe", "wslpath" }
  -- flag = "-w"
  -- p = "some_path"
  -- local cmd = vim.list_extend(bin, { flag, p }) -- correct
  -- local r = vim.system(cmd, { text = true }):wait()

  -- local r = vim.system({ unpack(bin), flag, p }, { text = true }):wait() -- broken
end

local _ = table_access

--=access_local_vars
local M = {}

-- interesting variable we want access to from test file
local string_to_int = {} ---@type table<string, integer>
M.get_path_id = function(some_string) return string_to_int[some_string] end

-- 1. Additional API (M._private_func)
--    * pragmatic increasing API surface
-- 2. Environment based injection (if os.getenv("DEBUG") _get_variable())
--    * config in test script needed
-- 3. metatable-proxy (hidden/undocumented metatable or __index hook)
--    * encapsulates, can be considered as language hack
-- 4. Factory Pattern (M.new_context())
--    * seperates state from logic and eliminates global/file-wide state
-- 5. Upvalue Introspection (debug.getupvalue)
--    um unmodifizierten Blackbox-Code ohne Moduländerung zu testen.
--    *  workarond via lua method

-- method 1+2 not very interesting

-- method 3
-- Metatabelle allows access to interal states,
-- but does not show up when using pairs(M) or vim.print(M).
setmetatable(M, {
  __index = function(_, key)
    if key == '__internal_state' then return string_to_int end
  end,
})
-->cat test.lua
-- local com = require("common")
-- local internal_map = com.__internal_state
-- internal_map["secret_project"] = 777
-- assert(com.get_path_id("secret_project") == 777)
-- print("✓ Metatable-Proxy-Test: OK.")

-- method 4
M.new_context = function()
  return {
    project_to_pid = {},
    hash_to_pathid = {},
    pid_counter = 0,
  }
end
-->cat test.lua
-- local com = require("buf3_payload")
-- local ctx1 = com.new_context() -- Test 1 with own context
-- ctx1.project_to_pid["p1"] = 100
-- local ctx2 = com.new_context() -- Test 2 with own context
-- assert(com.get_path_id(ctx1, "p1") == 100)
-- assert(com.get_path_id(ctx2, "p1") == nil)
-- print("✓ Factory/Context-Pattern: OK")

-- method 5
-- no code change in original
-->cat test.lua
-- local function get_private_table(target_func, var_name)
--     local i = 1
--     while true do
--         local name, val = debug.getupvalue(target_func, i)
--         if not name then break end
--         if name == var_name then return val end
--         i = i + 1
--     end
-- end
-- local some_variable = get_private_table(mod.get_path_id, "some_variable")

-- https://luals.github.io/wiki/annotations/
-- https://emmylua.github.io/annotation.html
-- https://github.com/LuaLS/lua-language-server/issues/980

---@param cmd string|string[]
M.luals_nochain = function(cmd)
  -- SHENANIGAN emmylua/luals can not see through chained type construction, must use if else
  -- local data = type(cmd) == 'table' and table.concat(cmd, '\n') or cmd
  local data ---@type string
  if type(cmd) == 'string' then
    data = cmd
  else
    data = table.concat(cmd, '\n')
  end
  if data == '' then return true, nil end
  local _has_trailing_nl = data:match '\r?\n$' ~= nil
end

-- local uv = vim.uv
-- local fd = uv.fs_open("example.txt", "r", 438)
-- if fd then
--     local stat = uv.fs_fstat(fd)
--     local data = uv.fs_read(fd, stat.size, 0)
--     uv.fs_close(fd)
--     print(data) -- Contains the entire file string
-- end

return M
