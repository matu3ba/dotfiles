--! Options and global variables
-- luacheck: globals vim
-- luacheck: no max line length
local utils = require 'my_utils'

-- all vim options
-- https://codeberg.org/EvanHahn/dotfiles/src/commit/91685f0a629b584eb99ba715c441b918b9565ff0/home/vim/.config/nvim/init.vim
-- toggle lsp loclist,quickfixlist https://erock-git-dotfiles.pgs.sh/tree/main/item/dot_config/nvim/init.lua.html

-- Most often used toggle options
-- :set binary nobinary
-- :setlocal display=uhex

-- overwrite showing of fileformat for inspection, see :h ++ff
-- easier to use
-- fd --type f . -x dos2unix
-- fd --type f . -x unix2dos
-- :e ++ff=unix file.txt
-- :w ++ff=unix file.txt
-- :e ++enc=utf-8 file.txt
-- :w ++enc=latin1 newfile

--vim.o.guicursor         = '';
local function load_options()
  local setvars = {
    --coq_settings = { auto_start = true },
    --doge_mapping = "<leader>dog"; --idea get doge to work
    --vim_be_good_log_file = true,
    mapleader = ' ',
    material_lighter_contrast = false,
    material_style = 'palenight', -- default, darker, lighter, oceanic, deep ocean, palenight
    -- nvimgdb_use_cmake_to_find_executables = 0, -- nvim-gdb too slow
    -- nvimgdb_use_find_executables = 0, -- nvim-gdb too slow
    python3_host_prog = vim.fn.exepath 'python', -- for virtualenv use linux-cultist/venv-selector.nvim
    rg_derive_root = true,
    rustfmt_autosave = true,
    -- libbuf_log_level = "trace",
    loaded_perl_provider = 0, -- no checkhealth errors
    loaded_ruby_provider = 0,
    loaded_node_provider = 0,
    loaded_python_provider = 0,
    loaded_python3_provider = 0,
  }
  for k, v in pairs(setvars) do
    vim.api.nvim_set_var(k, v)
  end
  --vim.g['gtest#gtest_command'] = 'build/runTests' -- test binary location
  -- vim.o.backupdir = utils.pathJoin(vim.fn.stdpath 'state', 'backup') -- not useful, cant be turned off in cli
  vim.o.backup = false
  -- window size is written by terminal and given as
  -- vim.o.columns/vim.o.lines
  -- clipboard :h clipboard-osc52, :h clipboard-wsl, :h
  -- use Windows Terminal, a terminal supporting osc52 or add logic below
  if utils.isRemoteSession() then
    vim.g.clipboard = {
      name = 'OSC 52',
      copy = {
        ['+'] = require('vim.ui.clipboard.osc52').copy '+',
        ['*'] = require('vim.ui.clipboard.osc52').copy '*',
      },
      paste = {
        ['+'] = require('vim.ui.clipboard.osc52').paste '+',
        ['*'] = require('vim.ui.clipboard.osc52').paste '*',
      },
    }
  elseif utils.isWSL() then
    local host_win_username = (vim.fn.system('cmd.exe /c echo %USERNAME% 2>/dev/null'):gsub('\n', ''):gsub('\r', ''))
    local win32yank_path = '/mnt/c/Users/' .. host_win_username .. '/.local/bin'
    vim.env.PATH = vim.env.PATH .. ':' .. win32yank_path
    -- add to rtp
    ---@diagnostic disable-next-line: unnecessary-if
    if vim.fn.executable 'win32yank.exe' then
      -- use faster clipboard, if available
      vim.g.clipboard = {
        name = 'win32yank-wsl',
        copy = {
          ['+'] = 'win32yank.exe -i --crlf',
          ['*'] = 'win32yank.exe -i --crlf',
        },
        paste = {
          ['+'] = 'win32yank.exe -o --lf',
          ['*'] = 'win32yank.exe -o --lf',
        },
        cache_enabled = true,
      }
    else
      vim.g.clipboard = {
        name = 'WslClipboard',
        copy = {
          ['+'] = 'clip.exe',
          ['*'] = 'clip.exe',
        },
        paste = {
          ['+'] = 'powershell.exe -c [Console]::Out.Write($(Get-Clipboard -Raw).tostring().replace("`r", ""))',
          ['*'] = 'powershell.exe -c [Console]::Out.Write($(Get-Clipboard -Raw).tostring().replace("`r", ""))',
        },
        cache_enabled = 0,
      }
    end
  else
    vim.o.clipboard = 'unnamedplus' -- system clipboard (broken in firefox)
  end
  vim.o.cmdheight = 0 -- shortcut vim.o.ch
  vim.o.completeopt = 'menuone,noselect' -- also used with coq_nvim
  --vim.o.completeopt = 'menu,menuone,noselect' --nvim-cmp
  vim.opt.cursorline = true
  -- # EditorConfig as defined in https://EditorConfig.org
  -- root = true
  -- charset = utf-8
  -- [{*.h,*.c,*.cpp}]
  -- indent_style = tab
  -- indent_size = tab
  -- tab_width = 2
  -- # Indentation override for JS files under lib directory
  -- # [lib/**.js]
  -- # indent_style = space
  -- # indent_size = 2
  -- vim.g.editorconfig = true -- add .editorconfig, see editorconfig.org
  vim.o.errorbells = false
  -- vim.o.grepprg = 'grepprg' -- default: grep -n $* /dev/null
  -- vim.o.grepformat = '%f:%l:%c:%m,%f:%l:%m' -- default: %f:%l:%m,%f:%l%m,%f  %l%m
  vim.o.hidden = true
  vim.o.hlsearch = true --false
  vim.o.ignorecase = true --lower case chars also search for upper ones
  vim.o.incsearch = true --highlight as searching
  vim.o.isfname = vim.o.isfname .. ',@-@'
  --vim.o.laststatus = 3 --one global statusline instead of per window
  vim.o.laststatus = 3 --disappearing statusline
  vim.o.lazyredraw = true -- no redraw screen in mid of macro
  vim.o.mouse = 'nv'
  vim.o.number = true
  vim.o.relativenumber = true
  vim.o.shortmess = vim.o.shortmess .. 'c'
  vim.o.showmode = false
  vim.o.signcolumn = 'yes'
  vim.o.smartcase = true --automatic lower except when upper chars
  vim.o.smartindent = true
  vim.o.termguicolors = true
  -- neovim core has to this date no path functions + separator in core and neither stdpath
  vim.o.undodir = utils.pathJoin(tostring(vim.fn.stdpath 'state'), 'undodir') --undodir
  vim.o.undofile = true
  vim.o.updatetime = 50
  vim.o.wildmode = 'longest,list' --C-d: possible completions, C-n|p cycle results
  vim.o.scrollback = 100000 -- max terminal scrollback without autcommand annoyance
  if vim.fn.has 'win32' == 1 then
    -- workaround https://github.com/neovim/neovim/issues/34596
    local function query_app_path(hive)
      local out = vim.fn.system({
        'reg.exe',
        'query',
        hive .. [[\Software\Microsoft\Windows\CurrentVersion\App Paths\pwsh.exe]],
        '/ve',
      })
      if vim.v.shell_error ~= 0 then
        return nil
      end
      local path = out:match('REG_SZ%s+([^\r\n]+)')
      return path and path:gsub('^"(.*)"$', '%1') or nil
    end

    local function ensure_pwsh_in_path()
      if vim.fn.executable('pwsh') == 1 then
        return true
      end
      local candidates = {
        query_app_path('HKCU'),
        query_app_path('HKLM'),
        vim.fs.joinpath(vim.env.ProgramFiles or '', 'PowerShell', '7', 'pwsh.exe'),
        vim.fs.joinpath(vim.env.LOCALAPPDATA or '', 'Microsoft', 'WindowsApps', 'pwsh.exe'),
        vim.fs.joinpath(vim.env.USERPROFILE or '', 'scoop', 'shims', 'pwsh.exe'),
        vim.fs.joinpath(vim.env.ProgramData or '', 'chocolatey', 'bin', 'pwsh.exe'),
      }
      for _, exe in ipairs(candidates) do
        if exe and exe ~= '' and vim.fn.executable(exe) == 1 then
          local dir = vim.fs.dirname(exe)
          vim.env.PATH = dir .. ';' .. (vim.env.PATH or '')
          return vim.fn.executable('pwsh') == 1
        end
      end

      return false
    end
    local is_pwsh = ensure_pwsh_in_path()
    -- PowerShellEditorServices https://github.com/PowerShell/PowerShellEditorServices
    -- SHENNANIGAN This setup is not the default behavior for neovim with default actions not working out of the box:
    -- :'<,'>:w !git<CR>
    -- :.!git<CR>
    -- https://stackoverflow.com/questions/2575545/vim-pipe-selected-text-to-shell-cmd-and-receive-output-on-vim-info-command-line
    -- previously i had -NonInteractive, not sure if that broke breaking bang commands (not executed via script)
    -- vim.opt.shellredir = '2>&1 | Out-File -Encoding UTF8 %s'
    -- vim.opt.shellpipe = '2>&1 | Out-File -Encoding UTF8 %s'
    -- if vim.fn.executable 'pwsh.exe' == 1 then
    --   vim.opt.shell = 'pwsh.exe'
    --   vim.opt.shellcmdflag = '-NonInteractive -NoLogo -ExecutionPolicy RemoteSigned -Command '
    -- else
    --   vim.opt.shell = 'powershell.exe'
    --   vim.opt.shellcmdflag =
    --     '-NonInteractive -NoLogo -NoProfile -ExecutionPolicy RemoteSigned -Command [Console]::InputEncoding=[Console]::OutputEncoding=[System.Text.Encoding]::UTF8; '
    -- end

    vim.o.shelltemp = false
    vim.o.shell = is_pwsh and 'pwsh' or 'powershell'
    vim.o.shellcmdflag = '-NoLogo -NoProfile -ExecutionPolicy RemoteSigned -Command '
      .. '[Console]::InputEncoding=[Console]::OutputEncoding=[System.Text.UTF8Encoding]::new();'
      .. "$PSDefaultParameterValues['Out-File:Encoding']='utf8';"

    if is_pwsh then
      vim.o.shellcmdflag = vim.o.shellcmdflag .. "$PSStyle.OutputRendering = 'PlainText';"
      vim.env.__SuppressAnsiEscapeSequences = '1'
    end

    vim.o.shellpipe = '> %s 2>&1'
    vim.o.shellquote = ''
    vim.o.shellxquote = ''

  else
    vim.opt.shell = 'fish'
  end
  -- https://vi.stackexchange.com/questions/3484/disable-swap-file-for-large-files
  -- https://vim.fandom.com/wiki/Faster_loading_of_large_files
  -- disable with -n or :set noswapfile
  --   nvim -u NONE or use less
  --   unusing all the plugins etc https://github.com/LunarVim/bigfile.nvim
  vim.o.directory = utils.pathJoin(tostring(vim.fn.stdpath 'state'), 'swap') --swap directory
  vim.o.swapfile = true
  -- spell: 'z=', 'zW', 'zg', 'zG', 'zw', 'zuW', 'zug', 'zuG', 'zuw'

  if utils.is_windows == true then
    -- workaround windows global system installation not being able to write
    -- C:\Program Files\Neovim\share\nvim\runtime\spell
    vim.o.spelllang = 'en'
  else
    vim.o.spelllang = 'en,de'
  end
  --vim.o.scrolloff         = 8; view movements: z+b|z|t, <C>+y|e (one line), ud (halfpage), bf (page, cursor to last line)
  vim.wo.colorcolumn = '80,120,150'
  vim.wo.list = true
  vim.wo.listchars = 'tab:⇨|,nbsp:␣,trail:‗,extends:>,precedes:<' --eol:↵, tab:|⇆⇥_, tab:‗‗,
  vim.wo.number = true
  vim.wo.relativenumber = true
  vim.wo.signcolumn = 'yes'
  vim.wo.spell = false
  vim.wo.wrap = false

  -- idea :set formatoptions-=cro
  -- to fix //-comments being annoying
  -- https://superuser.com/questions/271023/can-i-disable-continuation-of-comments-to-the-next-line-in-vim

  -- print current filetype for nvim, treesitter
  -- :lua print(vim.bo.filetype)
  -- :lua print(require("nvim-treesitter.parsers").filetype_to_parsername[vim.bo.filetype])
  -- see also :h comment.ft.calculate

  -- buffer options are only applied from within the buffer, ie via autocommand.
  -- note: https://stackoverflow.com/a/159065
  -- vim.bo.expandtab = false --use Tab character on pressing Tab key
  -- vim.bo.expandtab = false --expand tabs to spaces: use fuzzy impl
  -- vim.bo.shiftwidth = 2 --visual mode >,<-key: number of spaces for indentation
  -- vim.bo.tabstop = 2 --Tab key: number of spaces for indentation
  -- tabstop/expandtab breaks inconsistently for c++ and lua

  -- :retab just works, so no need for extab
  --set softtabstop=4
  --:lua vim.env.LD_LIBRARY_PATH="./lib", :let $LD_LIBRARY_PATH = "./lib"
end

load_options()
