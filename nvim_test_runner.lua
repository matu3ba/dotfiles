-- Usage
-- * nvim --headless --clean -l nvim_test_runner.lua
-- * DEBUG=1 nvim --headless --clean -l nvim_test_runner.lua
-- * find . -name "*.lua" | entr -c nvim --headless --clean -l nvim_test_runner.lua

--=imports
--=tests_state
--=functions
--=tests_exec
--=tests_result

-- No convention in neovim how to do debug logs, log redirection etc.
local is_debug = os.getenv 'DEBUG' == '1' or os.getenv 'NVIM_LOG_LEVEL' == 'debug'
local home = vim.fs.normalize(vim.uv.os_homedir())
assert(home, '❌ FAIL: could not find $HOME')
local want_dir = vim.fs.joinpath(home, 'dotfiles')
local current_dir = vim.fs.normalize(vim.uv.cwd())
assert(want_dir == current_dir, string.format("❌ FAIL: current_dir: '%s', wanted_dir: '%s'", current_dir, want_dir))
local lua_dir = vim.fs.joinpath(want_dir, '.config', 'nvim', 'lua')
local path_pattern = vim.fs.joinpath(lua_dir, '?.lua')
package.path = path_pattern .. ';'

package.loaded['my_utils'] = nil

--=imports
local ut = require 'my_utils'
-- print('moduls:', vim.inspect(bu)) -- debug

--=tests_state
local failures = 0

--=functions
local function debug_print(str)
  if is_debug then print(str) end
end

local function assert_eq(expected, actual, desc)
  if expected ~= actual then
    print(string.format("❌ FAIL: '%s | Exp: '%q' | Act: '%q'", desc, expected, actual))
    failures = failures + 1
  else
    debug_print(string.format('✅ PASS: %s', desc))
  end
end

-- local function assert_deep_eq(expected, actual, desc)
--   if not vim.deep_equal(expected, actual) then
--     print(string.format("❌ FAIL: '%s' | Exp: '%s' | Act: '%s'", desc, vim.inspect(expected), vim.inspect(actual)))
--     failures = failures + 1
--   else
--     debug_print(string.format('✅ PASS: %s', desc))
--   end
-- end

local function run_ut_shift(text, start_b, end_b, dir, mode)
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, { text })
  local win = vim.api.nvim_open_win(buf, true, { relative = 'editor', row = 0, col = 0, width = 40, height = 5, style = 'minimal' })

  vim.api.nvim_win_call(win, function()
    vim.api.nvim_win_set_cursor(win, { 1, start_b - 1 })
    vim.cmd.normal { 'v', bang = true }
    vim.api.nvim_win_set_cursor(win, { 1, end_b - 1 })

    ut.textSelectionShift(dir, mode)
  end)

  local res = vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1] or ''
  vim.api.nvim_win_close(win, true)
  vim.api.nvim_buf_delete(buf, { force = true })
  return res
end

local function run_shift_tests()
  debug_print 'run_shift_tests..'

  -- ASCII Tests (shifting inside strings)
  assert_eq('adbce', run_ut_shift('abcde', 2, 4, 'right', 'wraparound'), 'ASCII R Wrap')
  assert_eq('acdbe', run_ut_shift('abcde', 2, 4, 'left', 'wraparound'), 'ASCII L Wrap')
  assert_eq('a bce', run_ut_shift('abcde', 2, 4, 'right', 'saturation'), 'ASCII R Sat')
  assert_eq('acd e', run_ut_shift('abcde', 2, 4, 'left', 'saturation'), 'ASCII L Sat')

  -- UTF-8 Multibyte Tests (🚀 = 4 Bytes [1-4], 🔥 = 4 Bytes [5-8])
  assert_eq('🔥🚀', run_ut_shift('🚀🔥', 1, 8, 'right', 'wraparound'), 'UTF8 R Wrap')
  assert_eq(' 🚀', run_ut_shift('🚀🔥', 1, 8, 'right', 'saturation'), 'UTF8 R Sat')

  debug_print 'run_shift_tests done'
end

--=tests_exec
run_shift_tests()

--=tests_result
if failures > 0 then
  vim.cmd.cquit()
else
  debug_print 'Result: OK.'
  os.exit(0)
end
