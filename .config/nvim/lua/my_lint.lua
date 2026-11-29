--! Dependency nvim-lint
--:h

local ok_lint, lint = pcall(require, 'lint')
if not ok_lint then return end

--== installing freestanding python
--https://github.com/allyourcodebase/cpython

--==installing pip + uv
--Windows: py -m pip install --upgrade pip
--         py -m ensurepip --upgrade
--         py -m pip install uv
--         py -m uv tool install TOOL
--Linux/Mac: python -m ensurepip --upgrade
-- pip install --user uv
-- pip install uv

--==uv usage (standalone installation)
-- uv tool install
-- uv tool uninstall
-- uv tool upgrade --all
-- uv python install 3.12
-- uv self update

--==tools
-- uv tool install chardet
-- uv tool install cppman
-- uv tool install ruff
-- uv tool install ty
-- uv tool install weasyprint
-- uv tool install yt-dlp
--
-- cppman -c -m true -s cppreference.com
-- man std::thread
-- idea https://github.com/codex-semantics-library/codex

--==installing pixi
-- git clone 'https://github.com/prefix-dev/pixi'
-- cargo install --locked --git https://github.com/prefix-dev/pixi.git pixi

-- idea codespell for spell checking
-- idea codespell for non-english texts
-- https://sean.fish/x/blog/codespell-ignorelists-neovim/
-- idea Harper for text grammar checking

-- idea https://oneuptime.com/blog/post/2026-03-18-lint-validate-containerfiles-podman/view
-- * hadolint (Containerfile, shellcheck)
-- * yamllint
-- * codespell (misspells https://github.com/codespell-project/codespell)
-- * harper (grammar https://github.com/Automattic/harper)

--=emmylua_check
-- https://github.com/neovim/neovim/blob/master/.emmyrc.json
-- VIMRUNTIME=$(nvim --headless -c 'lua io.write(vim.env.VIMRUNTIME)' -c "qa" 2>&1) emmylua_check --warnings-as-errors .
-- fish: env VIMRUNTIME=(nvim --headless -c 'lua io.write(vim.env.VIMRUNTIME)' -c 'qa' 2>&1) emmylua_check --warnings-as-errors .
-- VIMRUNTIME=$(~/.local/nvim-master/bin/nvim --headless -c 'lua io.write(vim.env.VIMRUNTIME)' -c 'qa' 2>&1) emmylua_check --warnings-as-errors .
-- fish: env VIMRUNTIME=(~/.local/nvim-master/bin/nvim --headless -c 'lua io.write(vim.env.VIMRUNTIME)' -c 'qa' 2>&1) emmylua_check --warnings-as-errors .
-- plugin path: NVIM_APPNAME=nvim-master ~/.local/nvim-master/bin/nvim --headless -c 'lua io.write(vim.fn.stdpath("data"))' -c 'qa'

--==.emmyrc.json not enabled
-- "runtime": {
--   "version": "LuaJIT",
--   "requirePattern": [
--     "?.lua",
--     "?/init.lua",
--     "lua/?.lua",
--     "lua/?/init.lua"
--   ]
-- },
-- "workspace": {
--   "library": [
--     "$VIMRUNTIME",
--     "~/.local/share/nvim-master/site/pack/core/opt",
--     {
--     "path": "~/.local/share/nvim-master/lazy",
--     "ignoreDir": ["test", "tests", "spec"]
--     }
--   ]
-- },
-- "diagnostics": {
--   ..
--   "disable": [
--     ..
--     "missing-global-doc",
--     "unnecessary-assert",
--     "require-module-not-visible",
--     "invert-if",
--     "preferred-local-alias",
--     "global-in-non-module"
--   ],
--
--   "severity": {
--     ..
--     "code-style-check": "warning",
--     "invert-if": "warning",
--     "preferred-local-alias": "warning"
--     "redefined-local": "warning",
--     "unnecessary-assert": "warning",
--     "unnecessary-if": "warning",
--     "unused": "warning",
--   }
-- },
-- "strict" :{
--   ..
--   "requirePath": true,
-- }

--=luacheck
-- * slower, but more flexible
-- luacheck: push ignore
-- luacheck: pop ignore
-- luacheck: globals vim
-- luacheck: no max line length
-- See also https://github.com/LuaLS/lua-language-server/wiki/Annotations
-- lua = { 'luacheck' },

lint.linters_by_ft = {
  -- clang14 introduced:
  -- // NOLINTBEGIN
  -- // NOLINTEND
  -- // NOLINTBEGIN(errorclass)
  -- somecode // NOLINT
  c = { 'clangtidy' }, -- codex
  cpp = { 'clangtidy' },
  -- # ignore ruff lints for whole file (too long line)
  -- # ruff: noqa: E501 E701
  -- # ignore ruff lints with at end eof line:
  -- # noqa: F821
  -- # ignore ty lints with at end eof line:
  -- # type: ignore
  -- older systems and installing libs: pip install pipx
  -- To adjust system PATH, use python -m pipx ensurepath
  -- pipx install ruff
  -- Converting to pipx might require to rm ~/.local/bin/deps
  -- fd -e py --max-depth=1 -x ruff check {}
  -- fd -e py --max-depth=1 -x ruff check --fix {}

  nix = { 'statix', 'deadnix' },
  python = { 'ruff' },
  -- # shellcheck disable=SC2016
  sh = { 'shellcheck' },
  terraform = { 'tflint', 'trivy' },
  ['terraform-vars'] = { 'tflint' },
}

local ruff = lint.linters.ruff
-- E501: max line length
-- E701: Multiple statements on one line.
-- --line-length 150
ruff.args = {
  '--quiet',
  '--ignore',
  'E501,E701,E702',
  '-',
}

-- clang-tidy -checks='bugprone-*,cert-*,clang-analyzer-*,cppcoreguidelines-*,hicpp-*' file.c -- [clang[++]|gcc|g++]-flags
-- -hicpp occasionally must be disabled.
-- misc-* opinionated
-- modernize-* bad for C interop (use 0 instead of nullptr to interop with C)
-- performance-* depends
-- portability-* depends
-- readability-* opinionated

-- # Checks
-- CHECKS="clang-*,cppcoreguidelines-*,modernize-*,performance-*,-clang-diagnostic-old-style-cast,-clang-diagnostic-sign-conversion,\
-- -modernize-use-auto,-cppcoreguidelines-special-member-functions,-cppcoreguidelines-pro-bounds-pointer-arithmetic,-cppcoreguidelines-pro-bounds-constant-array-index,\
-- -clang-diagnostic-conversion,-cppcoreguidelines-pro-bounds-array-to-pointer-decay,-cppcoreguidelines-pro-type-cstyle-cast,-clang-diagnostic-missing-variable-declarations,\
-- -clang-diagnostic-documentation-unknown-command,-clang-diagnostic-covered-switch-default"
--
-- # Warnings (from qtcreator - options - c++ - code model - clang)
-- WARN="-Weverything -Wno-c++98-compat -Wno-c++98-compat-pedantic -Wno-unused-macros -Wno-newline-eof -Wno-exit-time-destructors -Wno-global-constructors \
-- -Wno-gnu-zero-variadic-macro-arguments -Wno-documentation -Wno-shadow -Wno-switch-enum -Wno-missing-prototypes -Wno-used-but-marked-unused \
-- -Wno-unknown-pragmas -Wno-unused-parameter"
--
-- clang-tidy \
--     -checks="$CHECKS" \

-- local clangtidy = lint.linters.clangtidy
-- clangtidy.args = {
--   '--quiet',
-- }

---@param linter lint.Linter
---@return lint.Linter
local function systemd_run(linter)
  ---@type any
  local linter1 = linter
  local cwd = vim.fn.getcwd()
  local args = {
    '--user',
    '--collect',
    '--same-dir',
    '--quiet',
    '--pipe',
    '-p',
    'PrivateUsers=true',
    '-p',
    'ProtectSystem=true',
    '-p',
    'PrivateNetwork=true',
    '-p',
    string.format("BindReadOnlyPaths='%s':'%s'", cwd, cwd),
    '-E',
    'PATH=' .. os.getenv 'PATH',
    linter1.cmd,
  }
  linter1.cmd = 'systemd-run'
  vim.list_extend(args, linter1.args or {})
  linter1.args = args
  return linter1
end

local aucmds_lint = vim.api.nvim_create_augroup('aucmds_lint', { clear = true })

vim.api.nvim_create_autocmd({ 'BufWritePost' }, {
  group = aucmds_lint,
  callback = function()
    lint.try_lint()
    if vim.fn.executable 'typos' == 1 then lint.try_lint 'typos' end
    if vim.fn.executable 'biome' == 1 then
      local stat = vim.uv.fs_stat '/run/systemd/system'
      local is_booted = stat ~= nil and stat.type == 'directory'
      if vim.fn.executable 'systemd-run' == 1 and is_booted then lint.try_lint(nil, {
        wrap_linter = systemd_run,
      }) end
    end
  end,
})
