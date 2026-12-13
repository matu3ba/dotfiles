--! Commands not part of hydra or closely related derived ones
-- luacheck: globals vim
-- luacheck: no max line length

-- run commands
-- :! {cmd}, !% {cmd}
-- dont use these: :terminal {cmd} io.popen(), uv.spawn()
-- use instead: vim.system() [sync and async], fn.termopen({cmd}) [async], api.nvim_open_term [async]
-- rarely useful: api.nvim_open_term
-- vim.system({'echo', 'hello'}, { text=true }, function(obj)
--   print(obj.code)
--   print(obj.stdout)
--   print(obj.stderr)
-- end)
-- local obj = vim.system({'echo', 'hello'}, { text=true }):wait()
-- { code = 0, signal = 0, stdout = '..', stderr = '' }

-- :h vim.json.encode() for usage of vim.split, vim.json.encode, vim.json.decode
--  for line in vim.iter(vim.split(obj.stdout, "\n", { trimempty = true })) do
--    vim.print(line)
--  end

--vim.fn.setloclist(winnr, {}, ' ', { items = items })
--vim.fn.setqflist({}, " ", {nr = "$", items = entries})
--open qf/ll :copen|close,lopen|lclose (cope|ccl,lop|lcl) + height for open cmds
--open qf/ll if errors exist: cw|lw[indow], async filling needs cbo|lbo
--(c/l)ex[pr]! expr - create (q/l)l from expr + jump to first error
--cad[dbuffer]|laddb[uffer] add errors to (q/l)list
--(c/l)gete[xpr] expr - same as (c/l)ex[pr], but without jumping

-- nvim +':w ++p' /path/to/file
-- * does not work, because buffer must be associated with writable file
-- and +cmd is processed before file is loaded

--==Globals
local api = vim.api
local utils = require 'my_utils'
local home
if utils.is_windows == true then
  home = os.getenv 'HOMEPATH'
  assert(home ~= nil)
else
  home = os.getenv 'HOME'
  assert(home ~= nil)
end
local sep = utils.path_separator

--==edit_config
local add_cmd = api.nvim_create_user_command -- NOTE: lua does not follow symlinks
local config_edit = 'edit ' .. home .. sep .. 'dotfiles' .. sep .. '.config' .. sep .. 'nvim'
-- local config_edit = vim.fn.stdpath 'config' -- does not work on nix
-- add_cmd('CDv', config_edit .. sep .. 'lua' .. sep .. 'my_diffview.lua', {})
add_cmd('CAer', config_edit .. sep .. 'lua' .. sep .. 'my_aerial.lua', { desc = 'Aerial/lsp info' })
add_cmd('CBuf', config_edit .. sep .. 'lua' .. sep .. 'my_buf.lua', {})
add_cmd('CCmd', config_edit .. sep .. 'lua' .. sep .. 'my_cmds.lua', {})
add_cmd('CDap', config_edit .. sep .. 'lua' .. sep .. 'my_dap.lua', {})
add_cmd('CFmt', config_edit .. sep .. 'lua' .. sep .. 'my_fmt.lua', {})
add_cmd('CFzf', config_edit .. sep .. 'lua' .. sep .. 'my_fzf.lua', {})
add_cmd('CGdb', config_edit .. sep .. 'lua' .. sep .. 'my_gdb.lua', {})
add_cmd('CGs', config_edit .. sep .. 'lua' .. sep .. 'my_gitsign.lua', {})
add_cmd('CHa', config_edit .. sep .. 'lua' .. sep .. 'my_harpoon.lua', {})
add_cmd('CHydra', config_edit .. sep .. 'lua' .. sep .. 'my_hydra.lua', {})
add_cmd('CInit', config_edit .. sep .. 'init.lua', {})
add_cmd('CJfi', config_edit .. sep .. 'lua' .. sep .. 'my_jfind.lua', {})
add_cmd('CKey', config_edit .. sep .. 'lua' .. sep .. 'my_keymaps.lua', {})
add_cmd('CLi', config_edit .. sep .. 'lua' .. sep .. 'my_lint.lua', {})
add_cmd('CLsp', config_edit .. sep .. 'lua' .. sep .. 'my_lsp.lua', {})
add_cmd('CVis', config_edit .. sep .. 'lua' .. sep .. 'my_visits.lua', {})
add_cmd('COil', config_edit .. sep .. 'lua' .. sep .. 'my_oil.lua', {})
add_cmd('COpts', config_edit .. sep .. 'lua' .. sep .. 'my_opts.lua', {})
add_cmd('COver', config_edit .. sep .. 'lua' .. sep .. 'my_over.lua', {})
add_cmd('CPl', config_edit .. sep .. 'lua' .. sep .. 'my_plugins.lua', {})
add_cmd('CSt', config_edit .. sep .. 'lua' .. sep .. 'my_statusline.lua', {})
add_cmd('CSu', config_edit .. sep .. 'lua' .. sep .. 'my_surround.lua', {})
add_cmd('CTel', config_edit .. sep .. 'lua' .. sep .. 'my_telesc.lua', {})
add_cmd('CTre', config_edit .. sep .. 'lua' .. sep .. 'my_treesitter.lua', {})
add_cmd('CUtil', config_edit .. sep .. 'lua' .. sep .. 'my_utils.lua', {})
add_cmd('CMDiag', config_edit .. sep .. 'lua' .. sep .. 'my_multidiag.lua', {})

local lazy_packs_dir_edit = 'edit ' .. vim.fn.stdpath 'data'
add_cmd('DLazy', lazy_packs_dir_edit .. sep .. 'lazy/', {})

local df_edit = 'edit ' .. home .. sep .. 'dotfiles'
local df_edit_win_docs = df_edit .. sep .. 'windows' .. sep .. 'Documents'
local df_configs_edit = df_edit .. sep .. '.config'
local df_config_shells_edit = df_configs_edit .. sep .. 'shells'
local df_scr_edit = df_edit .. sep .. 'scr'
add_cmd('Dotf', df_edit, {})
add_cmd('Scripts', df_scr_edit, {})
add_cmd('Config', df_configs_edit, {})
add_cmd('Ghostty', df_configs_edit .. sep .. 'ghostty' .. sep .. 'config', {})
add_cmd('Aliases', df_config_shells_edit .. sep .. 'aliases', {})
add_cmd('AliasesGit', df_config_shells_edit .. sep .. 'aliases_git', {})
add_cmd('Examples', df_edit .. sep .. 'example', {})
add_cmd('Templates', df_edit .. sep .. 'templates', {})
add_cmd('Zigstd', 'edit ' .. home .. sep .. 'dev' .. sep .. 'zdev' .. sep .. 'zig' .. sep .. 'master' .. sep .. 'lib' .. sep .. 'std', {})
add_cmd('ZigFmtAll', '! zig fmt .', {})

-- PowerShell <= 6
local ps_config_edit = df_edit_win_docs .. sep .. 'WindowsPowerShell' .. sep .. 'Microsoft.PowerShell_profile.ps1'
add_cmd('PSConf', ps_config_edit, {})
-- PowerShell > 7
local pws_config_edit = df_edit_win_docs .. sep .. 'PowerShell' .. sep .. 'Microsoft.PowerShell_profile.ps1'
add_cmd('PWConf', pws_config_edit, {})

if utils.is_windows == false then
  -- we cant or dont want to unify all bashrcs
  local bashrc_edit = 'edit ' .. home .. sep .. 'dotfiles' .. sep .. '.bashrc'
  local fishrc_edit = 'edit ' .. home .. sep .. 'dotfiles' .. sep .. '.config' .. sep .. 'fish' .. sep .. 'config.fish'
  add_cmd('Bashrc', bashrc_edit, {})
  add_cmd('Fishrc', fishrc_edit, {})
else
  local df_write = '! ' .. home .. '\\dotfiles\\fileOverwrite.ps1'
  add_cmd('DotfWrite', df_write, {})
  -- should be unnecessary with https://github.com/neovim/neovim/issues/8587
  -- add_cmd('RmShada', '! rm ' .. vim.fn.stdpath 'data' .. '\\shada\\main.shada.tmp.X', {})
end

-- Visit mappings, commands and autocommands:
-- :map, :command. :autocmd

add_cmd('Style', function(opts) require('material.functions').change_style(opts.args) end, {
  nargs = 1,
  complete = function(_, _, _) return { 'darker', 'lighter', 'palenight', 'oceanic', 'deep ocean' } end,
})

add_cmd('StVis', function(opts) require('my_statusline').setVisualSetting(opts.args) end, {
  nargs = 1,
  -- corresponds to visual_setting_choices
  complete = function(_, _, _) return { 'min', 'cwd', 'pa', 'cwd_pa' } end,
})

--map('v', '<leader>b', '"+y', opts)
--buf_cwd = getcwd(0)
--=> zig build, if build.zig exists in current folder
--=> better use proper harpoon functions

-- lualatex --file-line-error --synctex=1 --output-directory=build

--add_cmd(
--    'Build',
--    function()
--buf_cwd = getcwd(0)
--        local foldername = vim.fn.expand('%') -- root folder, where (neo)vim was opened
--        local cmd = "terminal latexmk -pdflatex='pdflatex -file-line-error -synctex=1' -pvc -pdf -outdir=build " .. filename
--        vim.cmd 'tabnew'
--        vim.cmd(cmd)
--    end,
--    {}
--)
-- idea command to invoke chepa
--add_cmd(
--    'Chepa',
--    function()
--        --run command and thats it buf_cwd = vim.fn.getcwd(0)
--    end,
--    {}
--)

-- :enew | .!ls (only useful, if cleaning up buffers is faste)
add_cmd('Bda', [[:bufdo :bdelete]], {}) -- deleting all buffers except current one

-- REPLs for latex, clippy and cpp with linker mold
--_G.Pdfmain = function()
--  if _G.Pid_okular ~= nil and _G.Pid_okular > 0 then
--    _ = vim.fn.jobstop(_G.Pid_okular);
--    --assert(id == 1); fails on the second stop (the first is successful)
--    _G.Pid_okular = nil;
--  end
--  local this_tex_file = vim.fn.expand('%:p')
--  local line_number = vim.fn.line('.')
--  local okularcmd = 'okular --noraise --unique "' .. "build/main.pdf" .. '#src:' .. line_number .. ' ' .. this_tex_file .. '"'
--  _ = vim.defer_fn(function()
--    _G.Pid_okular = vim.fn.jobstart(okularcmd)
--    if _G.Pid_okular <= 0 then
--      print("_G.Pid_okular: could not launch okular");
--    end
--  end, 2000)
--  do i need to start the timer?
--end
--  only 1 instance is annoying --unique

--==nvim_latex
---@type integer|nil
_G.Pid_okular = nil
add_cmd('Pmsta', function()
  local this_tex_file = vim.fn.expand '%:p'
  local line_number = vim.fn.line '.'
  local okularcmd = 'okular --noraise "' .. 'build' .. sep .. 'main.pdf' .. '#src:' .. line_number .. ' ' .. this_tex_file .. '"'
  local job_id = vim.fn.jobstart(okularcmd)
  if job_id <= 0 then
    print '_G.Pid_okular: could not launch okular'
  else
    _G.Pid_okular = job_id
  end
end, {})
add_cmd('Pmsto', function()
  ---@type integer|nil
  local pid = _G.Pid_okular
  if pid and pid > 0 then
    vim.fn.jobstop(pid)
    _G.Pid_okular = nil
  end
end, {})
add_cmd('Pdffigure', function() vim.fn.jobstart('okular figures' .. sep .. vim.fn.expand '%:t:r' .. '.pdf') end, {})

-- prints either nt or n
-- add_cmd('Printmode', function() print(api.nvim_get_mode().mode) end, {})

-- add_cmd('Replpdflatex', function()
--   --local cmd = "terminal watchexec -e tex 'latexmk -pdf -outdir=build main.tex'"
--   local filename = vim.fn.expand '%'
--   local cmd = "terminal latexmk -pdflatex='pdflatex -file-line-error -synctex=1' -pvc -pdf -outdir=build " .. filename
--   vim.cmd 'tabnew'
--   vim.cmd(cmd)
-- end, {})
-- add_cmd('Repllualatex', function()
--   local cmd = "terminal latexmk -pvc -pdflatex='lualatex --file-line-error --synctex=1' -pdf -outdir=build main.tex"
--   vim.cmd 'tabnew'
--   vim.cmd(cmd)
-- end, {})
-- add_cmd('Repltikzall', function()
--   local cmd = "terminal cd figures; watchexec -e tikz './build_tikz.sh'"
--   print(cmd)
--   vim.cmd 'tabnew'
--   vim.cmd(cmd)
-- end, {})
-- add_cmd('Repltikzthis', function()
--   local bashcmd = [[cd figures; watchexec -w ]]
--     .. vim.fn.expand '%:t'
--     .. [[ "lualatex --shell-escape '\def\zzz{']]
--     .. vim.fn.expand '%:t'
--     .. [['} \input myscript.tex'"]]
--   --print(bashcmd)
--   local cmd = 'terminal ' .. bashcmd
--   vim.cmd 'tabnew'
--   vim.cmd(cmd)
-- end, {})
-- add_cmd('ReplpdeAll', function()
--   local cmd =
--     "terminal cd build; watchexec -w ../in -w ../src -w ../tst '$HOME/dev/git/cpp/mold/mold -run make -j8 && ./runTests && ./pde'"
--   vim.cmd 'tabnew'
--   vim.cmd(cmd)
-- end, {})
-- add_cmd('ReplpdeTest', function()
--   -- "terminal cd build; watchexec -w ../in -w ../src -w ../tst '$HOME/dev/git/cpp/mold/mold -run make -j8 && ./runTests'"
--   local cmd =
--     "terminal cd build; watchexec -w ../in -w ../src -w ../tst '$HOME/dev/git/cpp/mold/mold -run make -j8 && ./test_pde'"
--   vim.cmd 'tabnew'
--   vim.cmd(cmd)
-- end, {})
-- add_cmd('ReplpdeTestgdb', function()
--   local cmd = "terminal cd build; watchexec -w ../in -w ../src -w ../tst 'make -j8 && gdb -ex run ./runTests'"
--   vim.cmd 'tabnew'
--   vim.cmd(cmd)
-- end, {})
-- add_cmd('Buildpde', function()
--   local cmd = "terminal cd build; watchexec -w ../in -w ../src -w ../tst '$HOME/dev/git/cpp/mold/mold -run make -j8'"
--   vim.cmd 'tabnew'
--   vim.cmd(cmd)
-- end, {})
-- add_cmd('Test123', function()
--   local cmd = 'terminal echo ${HOME}'
--   vim.cmd 'tabnew'
--   vim.cmd(cmd)
-- end, {})

--==nvim_spacetab
add_cmd('Spacelen2', function()
  vim.bo.expandtab = true --expand tabs to spaces
  vim.bo.shiftwidth = 2 --visual mode >,<-key: number of spaces for indentation
  vim.bo.tabstop = 2 --Tab key: number of spaces for indentation
end, {})
add_cmd('Spacelen4', function()
  vim.bo.expandtab = true --expand tabs to spaces
  vim.bo.shiftwidth = 4 --visual mode >,<-key: number of spaces for indentation
  vim.bo.tabstop = 4 --Tab key: number of spaces for indentation
end, {})
add_cmd('Spacelen8', function()
  vim.bo.expandtab = true --expand tabs to spaces
  vim.bo.shiftwidth = 8 --visual mode >,<-key: number of spaces for indentation
  vim.bo.tabstop = 8 --Tab key: number of spaces for indentation
end, {})
add_cmd('Tablen2', function()
  vim.bo.expandtab = false --expand tabs to spaces
  vim.bo.shiftwidth = 2 --visual mode >,<-key: number of spaces for indentation
  vim.bo.tabstop = 2 --Tab key: number of spaces for indentation
end, {})
add_cmd('Tablen4', function()
  vim.bo.expandtab = false --expand tabs to spaces
  vim.bo.shiftwidth = 4 --visual mode >,<-key: number of spaces for indentation
  vim.bo.tabstop = 4 --Tab key: number of spaces for indentation
end, {})
add_cmd('Tablen8', function()
  vim.bo.expandtab = false --expand tabs to spaces
  vim.bo.shiftwidth = 8 --visual mode >,<-key: number of spaces for indentation
  vim.bo.tabstop = 8 --Tab key: number of spaces for indentation
end, {})

--==macros ----
-- stylua: ignore start
-- move "string" left of text in (text == "string")
-- use case: :ISwap is broken
--f=hveldvf"dbPa == ^jj
-- convert
--   QFETCH(std::string>("received_message");
-- to
--   QFETCH(std::string, received_message);
--f(f(xxhr,a üC$hhx^j
-- stylua: ignore end

--==regex
-- non-greedy search of \"..\" fields
add_cmd('SelLazyEscStr', [[/\\".\{-}\\"]], {}) -- non-greedy search of \"..\" fields
add_cmd('SelLazyStr', [[/".\{-}"]], {}) -- non-greedy search of \"..\" fields

--==debug
add_cmd('CoutDebug', [[execute 'normal! i' . 'std::cout << DEBUG << "\n";    // DEBUG' . '<Esc>']], {})
add_cmd('RmBufDebug', [[execute 'g/.*DEBUG$/del']], {}) -- non-greedy search of \"..\" fields

--==harpoon
-- send all quickfixlist files to harpoon
add_cmd('HSend', [[:cfdo lua require("harpoon.mark").add_file()]], {})

--==quickfix
-- nvim -q <(rg --vimgrep "BufReadPre") '+copen'
-- :gr -r 'foo' *
-- alternative: :grep /pattern/ **
-- :cdo s/Before/After/
-- nvim -q
-- :cexpr getline(1, '$')
-- Press <C-q> to add telescope results to quickfixlist
-- :copen opens, :ccl closes quickfixlist, C-w K moves qf list to top.
-- See :h :cdo for more help
-- :cfdo :badd %
-- add to harpoon
-- Review changes with diff before writing file
-- :w !diff % -
-- workaround diffput/diffget not working(in all visible windows) :bufdo diffoff

local setPlusAnd0Register = function(content)
  vim.fn.setreg('0', content)
  -- if vim.fn.hasclip
  vim.fn.setreg('+', content)
end

-- idea https://www.reddit.com/r/neovim/comments/1p5jeil/how_to_surround_visual_selection_in_quotes_or/
-- auxiliary function to deal with selection
-- better: :h operatorfunc, :h g@

-- Usage
--:'<,'>QFsetRange
-- :5,12QFsetRange
-- :7QFsetRange
---@param l1 integer
---@param l2 integer
local QFsetRange = function(l1, l2)
  if l1 == 0 or l2 == 0 then error 'Invalid buffer lines provided to QFsetRange' end
  -- convert 1-indexed human line args to 0-indexed API bounds (end is exclusive)
  local current_buf = 0 -- 0 represents the current active buffer
  local lines = api.nvim_buf_get_lines(current_buf, l1 - 1, l2, false)
  local fname = vim.fn.expand '%'
  local items = {}

  for i, l in ipairs(lines) do
    table.insert(items, {
      filename = fname,
      lnum = l1 + i - 1,
      text = l,
    })
  end
  vim.fn.setqflist(items, 'r')
end
add_cmd('QFsetRange', function(opts) QFsetRange(opts.line1, opts.line2) end, { range = true, desc = "'<,'>QFsetRange5,12QFsetRange,7QFsetRange" })

---@param l1 integer
---@param l2 integer
local QFsetValidPaths = function(l1, l2)
  if l1 == 0 or l2 == 0 then error 'Invalid buffer lines provided to QFsetValidPaths' end
  local current_buf = 0
  local lines = api.nvim_buf_get_lines(current_buf, l1 - 1, l2, false)
  for i, l in ipairs(lines) do
    if not vim.uv.fs_stat(l) then
      vim.print(i, l, 'not existing')
      return
    end
  end
  local cwd = vim.uv.cwd() or ''
  local items = {}
  for _, l in ipairs(lines) do
    local normrelpath = utils.pathNormRel(cwd, l)
    table.insert(items, {
      filename = normrelpath,
      lnum = 1,
      text = l,
    })
  end
  vim.fn.setqflist(items, 'r')
end
add_cmd('QFsetValidPaths', function(opts) QFsetValidPaths(opts.line1, opts.line2) end, { range = true, desc = "'<,'>QFsetValidPaths5,12QFsetValidPaths,7QFsetValidPaths" })

---- Scripting ----
-- copy path under cursor: yiW
-- pull current filename into where you are: Ctrl+R %
-- vimscript register assignment: :let @+ = expand("%:p")
-- Note: Relative paths are only respected until cwd. If path goes via parent dir, absolute path is returned.

--==nvim_path
--- Sets + register with path [[:line]:column]
---@param path string Path to set.
---@param line integer|nil Optional line to append
---@param column integer|nil Optional column to append
local setCursorInfo = function(path, line, column)
  local str = path
  if line ~= nil then str = str .. ':' .. tostring(line) end
  if column ~= nil then str = str .. ':' .. tostring(column) end
  setPlusAnd0Register(str)
end

local function get_bin()
  if vim.fn.has 'win32' == 1 then
    return { 'wsl.exe', 'wslpath' }
  elseif vim.fn.has 'win32unix' == 1 then
    return vim.fn.executable 'wslpath' == 1 and { 'wslpath' }
      or vim.fn.executable 'wsl.exe' == 1 and { 'wsl.exe', 'wslpath' }
      or { 'cygpath' }
  elseif vim.fn.has 'wsl' == 1 then
    return { 'wslpath' }
  end
  return nil
end

-- https://projectzero.google/2016/02/the-definitive-guide-on-win32-to-nt.html
-- https://fekir.info/post/windows-paths-what-a-mess/#_windows-does-not-support-paths-with-did-i-really-test-them
local function wslpath(flag, p)
  if not p or p == '' then return nil end
  local bin = get_bin()
  if not bin then return nil end

  -- If calling wsl.exe from MSYS2/Cygwin and `p` is an MSYS path (/c/Users/...),
  -- convert it to a Windows path first so wslpath understands it.
  if vim.fn.has 'win32unix' == 1 and bin[1] == 'wsl.exe' and p:match '^/' then
    local cyg = vim.system({ 'cygpath', '-w', p }, { text = true }):wait()
    if cyg.code == 0 and cyg.stdout ~= '' then
      p = cyg.stdout:gsub('[\r\n]+$', '')
    end
  end

  local cmd = vim.list_extend(bin, { flag, p })
  local r = vim.system(cmd, { text = true }):wait()
  return (r.code == 0 and r.stdout ~= '') and (r.stdout:gsub('[\r\n]+$', '')) or nil
end

-- toPathU: Any path -> Unix / WSL format (/mnt/c/Users/u/f)
--   * Assumes WSL/wslpath exists; handles DOS, WSL, MSYS, and UNC paths natively.
--   * C:\Users\u\f, C:/Users/u/f     -> /mnt/c/Users/u/f
--   * /mnt/c/Users/u/f               -> /mnt/c/Users/u/f
--   * /c/Users/u/f                   -> /mnt/c/Users/u/f
--   * /home/u/f                      -> /home/u/f
--   * \\wsl.localhost\<Distro>\home  -> /home
--   * \\server\share\f               -> /mnt/wsl/... or UNC mount (via wslpath -u)
local function toPathU(p)
  if not p or p == '' then return '' end
  local drive, rest = p:match('^([a-zA-Z]):[\\/](.*)')
  if not drive then
    drive, rest = p:match('^/([a-zA-Z])/(.*)')
  end
  if drive then
    return rest == '' and ('/mnt/' .. drive:lower()) or ('/mnt/' .. drive:lower() .. '/' .. rest:gsub('\\', '/'))
  end
  if p:match('^//') then
    p = p:gsub('/', '\\')
  elseif p:match('^/[^/]') then
    return p
  end
  return wslpath('-u', p) or 'wslpath not found or failed'
end

-- toPathM: Any path -> MSYS2 / Git Bash format (/c/Users/u/f)
--   * Standalone (never calls wslpath; works on pure Windows + Git Bash).
--   * C:\Users\u\f, C:/Users/u/f     -> /c/Users/u/f
--   * DEV:\foo                       -> /dev/foo
--   * /mnt/c/Users/u/f               -> /c/Users/u/f
--   * /c/Users/u/f, /home/u/f        -> /c/Users/u/f, /home/u/f
--   * \\server\share\f               -> //server/share/f
local function toPathM(p)
  local u = p:gsub('\\', '/'):gsub('^/mnt/', '/')
  return (u:gsub('^([^/:]+):', function(d) return '/' .. d:lower() end))
end

-- toPathW: Any path -> Win32 backslash format (C:\Users\u\f) xor UNC path
--   0. Basic UNC (\\ip\... or \\server\...) -> preserved as \\server\...
--   2. Strip /mnt prefix -> /c/...
--   3. MSYS /c/... or /dev/... -> C:\... or DEV:\...
--   3. Try wslpath -w (handles /mnt/c/..., /home/...)
--   4. Otherwise -> keep as DOS path with backslashes
local function toPathW(p)
  if not p or p == '' then return '' end
  -- 0. UNC path, so convert '/' to '\'
  if p:match('^[/\\][/\\]') then
    return (p:gsub('/', '\\'))
  end

  -- 1. Already Windows drive path (C:/... or C:\...): normalize slashes
  if p:match('^[A-Za-z]:[/\\]') then
    return (p:gsub('/', '\\'))
  end
  -- 2. MSYS2/Git Bash drive path (/c/Users/...): convert directly without wslpath
  local drive, rest = p:match('^/([A-Za-z])/(.*)$')
  if drive and not p:match('^/mnt/') then
    return drive:upper() .. ':\\' .. rest:gsub('/', '\\')
  end

  -- 3. WSL / Unix / UNC path (/mnt/c/..., /home/..., \\wsl.localhost\...): use wslpath -w
  local out = wslpath('-w', p)
  if out then return out end

  -- 4. probably Windows path, possibly normalized to '/'
  return (p:gsub('/', '\\'))
end

-- toPathN: Any path -> Win32 forward-slash format (C:/Users/u/f)
--   * Same as toPathW, with / separators.
local function toPathN(p)
  return (toPathW(p):gsub('\\', '/'))
end

-- stylua: ignore start
-- copy cwd into register 0 and '+' register
-- idea FWrel to provide in git readable format
local has_oil, oil = pcall(require, 'oil')
local has_myoil, myoil = pcall(require, 'my_oil')
if has_oil then
  assert(has_myoil)

  add_cmd('ODabs', function() setPlusAnd0Register(oil.get_current_dir()) end, {})
  add_cmd('ODabsM', function() setPlusAnd0Register(toPathM(oil.get_current_dir())) end, {})
  add_cmd('ODabsN', function() setPlusAnd0Register(toPathN(oil.get_current_dir())) end, {})
  add_cmd('ODabsU', function() setPlusAnd0Register(toPathU(oil.get_current_dir())) end, {})
  add_cmd('ODabsW', function() setPlusAnd0Register(toPathW(oil.get_current_dir())) end, {})

  add_cmd('ODrel', function() setPlusAnd0Register(utils.pathNormRelOnCwd(oil.get_current_dir())) end, {})

  add_cmd('OFabs', function() setPlusAnd0Register(oil.get_current_dir() .. oil.get_cursor_entry().parsed_name) end, {})
  add_cmd('OFabsM', function() setPlusAnd0Register(toPathM(oil.get_current_dir() .. oil.get_cursor_entry().parsed_name)) end, {})
  add_cmd('OFabsN', function() setPlusAnd0Register(toPathN(oil.get_current_dir() .. oil.get_cursor_entry().parsed_name)) end, {})
  add_cmd('OFabsU', function() setPlusAnd0Register(toPathU(oil.get_current_dir() .. oil.get_cursor_entry().parsed_name)) end, {})
  add_cmd('OFabsW', function() setPlusAnd0Register(toPathW(oil.get_current_dir() .. oil.get_cursor_entry().parsed_name)) end, {})

  add_cmd('OFrel', function() setPlusAnd0Register(utils.pathNormRelOnCwd(oil.get_current_dir() .. oil.get_cursor_entry().parsed_name)) end, {})

  if utils.is_windows then
    add_cmd('OExec', function() setPlusAnd0Register(myoil.pwshExec()) end, {})
    add_cmd('OCec', function() setPlusAnd0Register(myoil.pwshCdExec()) end, {})
  -- else
    -- Unimplemented
    -- add_cmd('OFExec', function() setPlusAnd0Register(myoil.fishExec) end, {})
    -- add_cmd('OFCec', function() setPlusAnd0Register(myoil.fishCdExec) end, {})
    -- add_cmd('OExec', function() setPlusAnd0Register(myoil.posixExec) end, {})
    -- add_cmd('OCec', function() setPlusAnd0Register(myoil.posixCdExec) end, {})
  end
end

-- only support basic cases, not crazy edge ones, because lua and neovim has nothing for that yet
add_cmd('Fabs', function() setPlusAnd0Register(api.nvim_buf_get_name(0)) end, {})
add_cmd('FabsM', function() setPlusAnd0Register(toPathM(vim.api.nvim_buf_get_name(0))) end, {})
add_cmd('FabsN', function() setPlusAnd0Register(toPathN(vim.api.nvim_buf_get_name(0))) end, {})
add_cmd('FabsU', function() setPlusAnd0Register(toPathU(vim.api.nvim_buf_get_name(0))) end, {})
add_cmd('FabsW', function() setPlusAnd0Register(toPathW(vim.api.nvim_buf_get_name(0))) end, {})

add_cmd('FabsDir', function() setPlusAnd0Register(vim.fs.dirname(api.nvim_buf_get_name(0))) end, {})
add_cmd('FabsDirM', function() setPlusAnd0Register(toPathM(vim.fs.dirname(api.nvim_buf_get_name(0)))) end, {})
add_cmd('FabsDirN', function() setPlusAnd0Register(toPathN(vim.fs.dirname(api.nvim_buf_get_name(0)))) end, {})
add_cmd('FabsDirU', function() setPlusAnd0Register(toPathU(vim.fs.dirname(api.nvim_buf_get_name(0)))) end, {})
add_cmd('FabsDirW', function() setPlusAnd0Register(toPathW(vim.fs.dirname(api.nvim_buf_get_name(0)))) end, {})

-- Functions with suffix U and W do not do special case handling or validation.
add_cmd('Frel', function() setPlusAnd0Register(utils.pathNormRelOnCwd(api.nvim_buf_get_name(0))) end, {})
add_cmd('FrelU', function() setPlusAnd0Register(utils.pathNormRelOnCwd(api.nvim_buf_get_name(0)):gsub('\\','/')) end, {})
add_cmd('FrelW', function() setPlusAnd0Register(utils.pathNormRelOnCwd(api.nvim_buf_get_name(0)):gsub('/', '\\')) end, {})
add_cmd('FrelDir', function() setPlusAnd0Register(vim.fs.dirname(utils.pathNormRelOnCwd(api.nvim_buf_get_name(0)))) end, {})
add_cmd('FrelDirU', function() setPlusAnd0Register(vim.fs.dirname(utils.pathNormRelOnCwd(api.nvim_buf_get_name(0))):gsub('\\', '/')) end, {})
add_cmd('FrelDirW', function() setPlusAnd0Register(vim.fs.dirname(utils.pathNormRelOnCwd(api.nvim_buf_get_name(0))):gsub('/', '\\')) end, {})
add_cmd('FrelLine', function() setCursorInfo(utils.pathNormRelOnCwd(api.nvim_buf_get_name(0)), api.nvim_win_get_cursor(0)[1], nil) end, {})
add_cmd('FrelCol', function()
  local line_col_pair = api.nvim_win_get_cursor(0)
  setCursorInfo(utils.pathNormRelOnCwd(api.nvim_buf_get_name(0)), line_col_pair[1], line_col_pair[2])
end, {})
add_cmd('FabsLine', function() setCursorInfo(api.nvim_buf_get_name(0), api.nvim_win_get_cursor(0)[1], nil) end, {})
add_cmd('FabsCol', function()
  local line_col_pair = api.nvim_win_get_cursor(0)
  setCursorInfo(api.nvim_buf_get_name(0), line_col_pair[1], line_col_pair[2])
end, {})
add_cmd('Fonly', function() setPlusAnd0Register(vim.fs.basename(api.nvim_buf_get_name(0))) end, {})
add_cmd('FLine', function() setCursorInfo(vim.fs.basename(api.nvim_buf_get_name(0)), api.nvim_win_get_cursor(0)[1], nil) end, {})
add_cmd('FCol', function()
  local line_col_pair = api.nvim_win_get_cursor(0)
  setCursorInfo(vim.fs.basename(api.nvim_buf_get_name(0)), line_col_pair[1], line_col_pair[2])
end, {})
add_cmd('ShAbsPath', function() print(vim.fn.expand '%:p') end, {})
add_cmd('ShDay', function() utils.printOrReplaceOsDate("%Y%m%d") end, { range=true })
add_cmd('ShTime', function() utils.printOrReplaceOsDate("%H:%M:%S") end, { range=true })
add_cmd('ShDate', function() utils.printOrReplaceOsDate("") end, { range=true })
-- stylua: ignore end

-- nothing portable for
add_cmd('MkdirPa', function(ctx)
  local path = ctx.fargs[1]
  if path == nil then return end
  local basename = vim.fn.fnamemodify(path, ':h')
  vim.fn.mkdir(basename, 'p')
  if basename ~= path then vim.cmd.edit(path) end
  -- vim.cmd.write()
end, { nargs = 1 })

--==zig
-- Retag only local files with https://github.com/gpanders/ztags
-- Use zls for the rest. To index everything, ramfs (/tmp) would
-- be probably best with
-- ```
--   PWD=$(pwd)
--   TMPPWD="/tmp/${PWD}"
--   mkdir -p "${TMPPWD}"
--   SRCPATH="${TMPPWD}/srcfiles"
--   ZIGPATH="${HOME}/dev/git/zi/zig/master/"
--   cd "${ZIGPATH}"
--   fd '${ZIGPATH}/.*.zig' src > "${SRCPATH}"
--   fd '${ZIGPATH}/.*.zig' lib/std >>"${SRCPATH}"
--   fd '.*.zig' lib/std >>"${SRCPATH}"
--   FILES=$(cat "${SRCPATH}")
--   ztags $FILES
--   if ! test -f "tags"; then (echo "no tags file"; exit 1); fi
-- ```
-- NOTE: vimscript wants us to use a list and substitute refuses to work
-- Output capturing from shell is unnecessary (io.popen)
-- api.nvim_exec(
-- [[
-- let b:filelist = systemlist("fd '.*.zig'")
-- let b:files = join(b:filelist, ' ')
-- let b:ztags_cmd = "ztags " . b:files
-- let b:res =  system(b:ztags_cmd)
-- ]], false)
-- FILES=$(fd '.*.zig' src/ lib/std/)
-- ztags -a -r $FILES
-- add_cmd('RetagZigComp', function()
--   -- if vim.bo.filetype == 'zig' then
--   -- FILES=$(fd -e zig . 'src/' 'lib/std/') && ztags -a -r $FILES
--   local fd_exec = plenary.job:new({ command = 'fd', args = { '-e', 'zig', 'src', 'lib' .. sep .. 'std' } }):sync()
--   local obj = vim.system({ 'fd', '-e', 'zig', 'src', 'lib' .. sep .. 'std' }, { text = true }):wait()
--   print("fd_exec", vim.print(obj.stderr))
--   plenary.job:new({ command = 'ztags', args = { '-a', '-r', unpack(fd_exec) } }):start()
--   vim.system({'ztags', '-a', '-r'}, { text = true }, function(obj) end)
--   -- end
-- end, {})
add_cmd('RetagZig', function()
  -- if vim.bo.filetype == 'zig' then
  local obj = vim.system({ 'fd', '.', '-e', 'zig', 'src' }, { text = true }):wait()
  if obj.stdout == nil then return end
  vim.system({ 'ztags', '-a', '-r', unpack(vim.split(obj.stdout, '\n', { plain = true })) }, { text = true }, function(obj_in)
    if obj_in.stderr ~= '' then print(obj_in.stderr) end
  end)
  -- end
end, {})

-- @return wanted remote according to wanted else empty string
local git_show_remote = function(cwd, wanted)
  -- run git remote and store as remote_names
  local rem = vim.system({ 'git', 'remote' }, { cwd = cwd, text = true }):wait()
  if rem.code ~= 0 or rem.stdout == '' then return '' end

  local remote_names = {}
  if rem.stdout == nil then return end
  for name in rem.stdout:gmatch '[^\r\n]+' do
    if name ~= '' then table.insert(remote_names, name) end
  end

  local want_pat = (wanted == 'git') and '^git@' or '^https?://'
  local function try(remote_name)
    local r = vim.system({ 'git', 'config', '--get', 'remote.' .. remote_name .. '.url' }, { cwd = cwd, text = true }):wait()
    if r.code ~= 0 or r.stdout == '' then return '' end
    if r.stdout == nil then return 'ERROR' end
    local url = r.stdout:gsub('%s+$', '')
    if not url:match(want_pat) then return '' end
    -- for https: drop trailing .git so /blob/... works
    if wanted == 'https' then url = url:gsub('%.git$', '') end
    return url
  end

  -- prefer origin if present
  for _, n in ipairs(remote_names) do
    if n == 'origin' then
      local v = try 'origin'
      if v ~= '' then return v end
      break
    end
  end

  for _, n in ipairs(remote_names) do
    local v = try(n)
    if v ~= '' then return v end
  end

  return ''
end

-- @return { git_root: string, relpath: string } or nil on error
local get_relpath_inrepo = function()
  local bufpath = api.nvim_buf_get_name(0)
  local res = vim.system({ 'git', 'rev-parse', '--show-toplevel' }, { text = true }):wait()
  if res.code ~= 0 then
    vim.notify('Not in git repository', vim.log.levels.ERROR)
    return nil
  end
  if res.stdout == nil then return 'ERROR' end
  local git_root = res.stdout:gsub('\n$', '')
  local relpath = vim.fs.normalize(bufpath):sub(#git_root + 2)

  return { git_root = git_root, relpath = relpath }
end

add_cmd('GITBranch', function()
  local info = get_relpath_inrepo()
  if not info then return end

  local remote = git_show_remote(info.git_root, 'https')
  if remote == '' then
    vim.notify('No remote is matching "https"', vim.log.levels.ERROR)
    return
  end

  local branch_res = vim.system({ 'git', 'rev-parse', '--abbrev-ref', 'HEAD' }, { cwd = info.git_root, text = true }):wait()
  if branch_res.code ~= 0 then
    vim.notify('Failed to get current branch', vim.log.levels.ERROR)
    return
  end

  if branch_res.stdout == nil then return 'ERROR' end
  local branch = branch_res.stdout:gsub('\n$', '')
  local link = remote .. '/blob/' .. branch .. '/' .. info.relpath
  setPlusAnd0Register(link)
  vim.notify('Link copied: ' .. link, vim.log.levels.INFO)
end, {})

add_cmd('GITPerma', function()
  local info = get_relpath_inrepo()
  if not info then return end

  local remote = git_show_remote(info.git_root, 'https')
  if remote == '' then
    vim.notify('No remote is matching "https"', vim.log.levels.ERROR)
    return
  end

  local sha_res = vim.system({ 'git', 'rev-parse', 'HEAD' }, { cwd = info.git_root, text = true }):wait()
  if sha_res.code ~= 0 then
    vim.notify('Failed to get commit SHA', vim.log.levels.ERROR)
    return
  end

  if sha_res.stdout == nil then return 'ERROR' end
  local sha = sha_res.stdout:gsub('\n$', '')
  local link = remote .. '/blob/' .. sha .. '/' .. info.relpath
  setPlusAnd0Register(link)
  vim.notify('Permalink copied: ' .. link, vim.log.levels.INFO)
end, {})

add_cmd('GITRemote', function()
  local info = get_relpath_inrepo()
  if not info then return end

  local remote = git_show_remote(info.git_root, 'git')
  if remote == '' then
    vim.notify('No remote is matching "git"', vim.log.levels.ERROR)
    return
  end

  setPlusAnd0Register(remote)
  vim.notify('Remote copied: ' .. remote, vim.log.levels.INFO)
end, {})
--==luafmt
-- https://github.com/nvim-lua/plenary.nvim/issues/474 prevents us from
-- using plenary for spawning another neovim instance like this:
-- add_cmd('CheckTests', function()
--   -- luacheck: push ignore
--   local tests_run = plenary.job:new({ command = 'nvim', args = { '--headless', '--noplugin', '-u', 'tests/minimal.lua', '-c', [["PlenaryBustedDirectory tests/ {minimal_init = 'tests/minimal.lua'}"]] } })
--   -- luacheck: pop ignore
--   tests_run:start()
--   tests_run:sync()
--   print(vim.inspect.inspect(tests_run:result()))
-- end, {})
add_cmd('CheckFmt', function()
  local obj = vim.system({ 'stylua', '--color', 'Never', '--check' }, { text = true }):wait()
  if obj.code ~= 0 then vim.print(obj.stdout) end
end, {})
add_cmd('FmtThis', function()
  local obj = vim.system({ 'stylua', '--color', 'Never' }, { text = true }):wait()
  if obj.code ~= 0 then print [[Formatting had warning or error. Run 'stylua .']] end
end, {})

--==nvim_util
-- Reload init.lua
-- Reloading your config is not supported with lazy.nvim, use :so instead
-- add_cmd('Reloadconfig', function() require('my_utils').reloadconfig() end, {})
add_cmd('Listpackages', function() require('my_utils').listpackages() end, {})
add_cmd('ReParse', function() require('my_utils').parseBufferToRegisters() end, {})
add_cmd('ReDump', function() require('my_utils').dumpRegistersToBuffer() end, {})

_G.beforeTogWrap_colorcolumn = '0'
add_cmd('TogWrap', function()
  local tmpcolcol = _G.beforeTogWrap_colorcolumn
  _G.beforeTogWrap_colorcolumn = vim.wo.colorcolumn
  vim.wo.colorcolumn = tmpcolcol
  if vim.wo.wrap == true then
    vim.wo.wrap = false
  else
    vim.wo.wrap = true
  end
end, {})

-- Workaround: override keybindings for gcc to call :s on current line
-- add_cmd('TogC89', function()
--   local is_ft_c = vim.bo.filetype == "c"
--   if is_ft_c then
--     if vim.o.commentstring == "// %s" then
--       vim.o.commentstring = "/* %s */"
--       vim.bo.commentstring = "/* %s */"
--     else
--       vim.o.commentstring = "// %s"
--       vim.bo.commentstring = "// %s"
--     end
--   end
--   print(vim.o.commentstring)
--   print(vim.bo.commentstring)
-- end, {})

add_cmd('PrintCwd', function() print(vim.uv.cwd()) end, {})

add_cmd('PrintAllWinOptions', function()
  local win_number = api.nvim_get_current_win()
  local v = vim.wo[win_number]
  local all_options = api.nvim_get_all_options_info()
  local result = ''
  for key, val in pairs(all_options) do
    if val.global_local == false and val.scope == 'win' then result = result .. '|' .. key .. '=' .. tostring(v[key] or '<not set>') end
  end
  print(result)
end, {})

-- uv.tty_get_winsize() for terminal window size
-- Note: The conversion froom vim.fn.getwininfo looks abit broken with sigla table entries.
add_cmd('PrintAllTabInfos', function()
  local windows = api.nvim_tabpage_list_wins(0)
  local reg_wins = {}
  local i = 1
  for _, win in pairs(windows) do
    local cfg = api.nvim_win_get_config(win) -- see nvim_open_win()
    -- check for absence of floating window
    if cfg.relative == nil or cfg.relative == '' then
      reg_wins[i] = {}
      local curwin_infos = vim.fn.getwininfo(win)
      if curwin_infos[1] ~= nil then
        -- reg_wins[i]["loclist"] = curwin_infos[1]["loclist"] -- unused
        -- reg_wins[i]["quickfix"] = curwin_infos[1]["quickfix"] -- unused
        -- reg_wins[i]["terminal"] = curwin_infos[1]["terminal"] --unused
        -- reg_wins[i]["topline"] = curwin_infos[1]["topline"] --unused
        -- reg_wins[i]["winbar"] = curwin_infos[1]["winbar"] -- unused
        reg_wins[i]['botline'] = curwin_infos[1]['botline'] -- botmost screen line
        reg_wins[i]['bufnr'] = curwin_infos[1]['bufnr'] -- buffer number
        reg_wins[i]['height'] = curwin_infos[1]['height'] -- window height excluding winbar
        reg_wins[i]['tabnr'] = curwin_infos[1]['tabnr']
        reg_wins[i]['textoff'] = curwin_infos[1]['textoff'] -- foldcolumn, signcolumn etc width
        reg_wins[i]['variables'] = curwin_infos[1]['variables'] --unused
        reg_wins[i]['width'] = curwin_infos[1]['width'] -- width (textoff to derive rightmost screen column)
        reg_wins[i]['wincol'] = curwin_infos[1]['wincol'] -- leftmost screen column of window
        reg_wins[i]['winid'] = curwin_infos[1]['winid']
        reg_wins[i]['winnr'] = curwin_infos[1]['winnr']
        reg_wins[i]['winrow'] = curwin_infos[1]['winrow'] -- topmost screen line
      end

      -- included with offset + 1 in winrow, wincol
      local winpos = api.nvim_win_get_position(win) -- top left corner of window
      reg_wins[i]['row'] = winpos[1]
      reg_wins[i]['col'] = winpos[2]

      i = i + 1
    end
  end
  print(vim.inspect(reg_wins))
end, {})

add_cmd('PrintBuffersWithProperties', function()
  local bufprops = {}
  local bufs = api.nvim_list_bufs()
  -- local buf_loaded = nvim_buf_is_loaded()
  for _, v in ipairs(bufs) do
    local name = api.nvim_buf_get_name(v)
    local is_loaded = api.nvim_buf_is_loaded(v)
    local ty = vim.bo[v].buftype
    local is_ro = vim.bo[v].readonly
    local is_hidden = vim.bo[v].bufhidden
    local is_listed = vim.bo[v].buflisted
    -- print( i, ', ', v, 'name:', name, 'loaded:', is_loaded, 'ty:', ty, 'ro:', is_ro, 'is_hidden:', is_hidden, 'is_listed:', is_listed)
    -- readonly, bufhidden, buflisted
    local row = { name, is_loaded, ty, is_ro, is_hidden, is_listed }
    bufprops[v] = row
  end
  for i, v in pairs(bufprops) do
    print(i, ', ', vim.inspect(v))
  end
  return bufprops
end, {})

-- Note: There may be options arguments added with dash or dashdash.
add_cmd('PrintCliArgs', function()
  local args = 'cli args: '
  for _, v in ipairs(vim.v.argv) do
    args = args .. v .. ' '
  end
  print(args)
end, {})

add_cmd('PrintLspClientsOfBuffer', function()
  local bufnr = api.nvim_get_current_buf()
  local clients = vim.lsp.get_clients { bufnr = bufnr }
  if next(clients) == nil then
    print 'none'
    return
  end
  vim.print(clients)
end, {})

local standards = {
  ['c89'] = { '-xc', '-std=c89' },
  ['c99'] = { '-xc', '-std=c99' },
  ['c11'] = { '-xc', '-std=c11' },
  ['c17'] = { '-xc', '-std=c17' },
  ['c23'] = { '-xc', '-std=c23' },
  ['c++17'] = { '-xc++', '-std=c++17' },
  ['c++20'] = { '-xc++', '-std=c++20' },
  ['c++23'] = { '-xc++', '-std=c++23' },
}

add_cmd('ClangdGlobal', function(opts)
  local flags = standards[opts.args]
  if not flags then
    vim.notify('Invalid standard: ' .. tostring(opts.args), vim.log.levels.ERROR)
    return
  end

  -- update clangd
  local existing = vim.lsp.config['clangd'] or {}
  vim.lsp.config(
    'clangd',
    vim.tbl_deep_extend('force', existing, {
      cmd = { 'clangd', '--enable-config=false' },
      init_options = { fallbackFlags = flags },
    })
  )
  vim.lsp.enable('clangd', false)
  vim.lsp.enable('clangd', true)

  -- update nvim-lint's clangtidy linter args to match
  local ok, lint = pcall(require, 'lint')
  if ok and lint.linters.clangtidy then
    lint.linters.clangtidy.args = vim.list_extend({ '--quiet', '--' }, flags)
    lint.try_lint()
  end
end, {
  nargs = 1,
  desc = 'Set C/C++ standard for clangd and nvim-lint (clangtidy)',
  complete = function() return vim.tbl_keys(standards) end,
})

--add_cmd('RunAsTask', function(params)
--  local bufname = api.nvim_buf_get_name(0)
--  local cmd = params.args
--  -- If no args, use the last yanked text as the command
--  if cmd == "" then
--    cmd = vim.fn.getreg("")
--  end
--  -- If we're in a terminal, use the cwd of the terminal
--  local cwd
--  if vim.startswith(bufname, "term://") then
--    cwd = vim.fn.expand(vim.split(bufname, "//", { plain = true })[2])
--  end
--  require("overseer").run_template({ name = "shell", params = { cmd = cmd }, cwd = cwd })
--end, { args = "*" })

-- source code for session creation with internal data representation is very convoluted
-- add_cmd('MksessTabView', function()
--   -- ensure 1 arg and use it as filepath
--   local old_sessopts = vim.o.sessionoptions
--   vim.o.sessionoptions = "blank,buffers,help,skiprtp,terminal,winsize"
--   vim.cmd[[mksession tabviewsess]]
--   vim.o.sessionoptions = old_sessopts
-- end, {})
-- idea optional argument in which register to copy the file path
--
--:%!jq

-- :Man for man page.
-- local mappings: K or C-], C-t, gO for outline

-- inbuild commands
-- :sort [u for unique lines] [n for numerical]
