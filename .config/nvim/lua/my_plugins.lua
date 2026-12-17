--! Plugin table used by lazy.nvim
-- luacheck: globals vim
-- luacheck: no max line length
-- idea: create dynlibs and nvim API https://git.mzte.de/LordMZTE/znvim
-- idea: look into plugins of https://github.com/fredrikaverpil/dotfiles/blob/main/nvim-fredrik/lazy-lock.json
return {
  -- lazy local dev: ~/projects
  -- clean cache:
  -- rm -fr $HOME/.cache/nvim/lazy
  -- rm -fr $HOME/.local/share/nvim/lazy
  --==Revert a plugin
  --:Lazy log pluginname
  --cursor on top of commit hash, then press r
  --See init.lua for snapshot generation: :BrowseSnapshots
  --Copy lazy-lock from snapshots and restore
  --  :e vim.fn.stdpath('config') .. '/lazy-lock.json'
  --  :e vim.fn.stdpath('data') .. '/lazy_snapshot'
  --  cp "$HOME/.local/share/nvim/FILE" "$HOME/.config/nvim/lazy-lock.json"
  --  :Lazy restore lazy-lock.json
  --Or for only 1 plugin from the lazy-lock: :Lazy restore pluginname
  -- { 'https://mzte.de/git/LordMZTE/znvim' },
  -- Debug plugins startuptime via: nvim -V1 --startuptime FILE
  -- To find which plugins to disable, use :verbose au BufEnter

  -- only used for plenary.strings.strdisplaywidth
  -- jit => linetabsize_col, but I can not find it in luajit
  -- see https://github.com/nvim-telescope/telescope.nvim/issues/2552

  -- no official plugin guide https://neovim.io/doc/user/lua-plugin/

  {
    'marko-cerovac/material.nvim',
    priority = 1000, --<l>ma
    config = function()
      require('material').setup {
        -- workaround https://github.com/marko-cerovac/material.nvim/issues/181
        disable = { colored_cursor = true },
      }
      vim.cmd.colorscheme 'material'
    end,
  },

  -- used to install lua-language-server and debugger
  -- only used to install lua-language-server
  -- { 'williamboman/mason.nvim', config = function() require('mason').setup() end },
  -- { 'jay-babu/mason-nvim-dap.nvim', config = function() require('mason-nvim-dap').setup() end },

  { --==LSP
    -- <leader> prefix r
    --:sh, gd,gi,gs,gr,K,<l>ca,<l>cd,<l>rf,[e,]e, UNUSED: <l>wa/wr/wl/q/f
    -- (workspace folders, loclist, formatting)
    { 'neovim/nvim-lspconfig' },

    -- Autocompletion
    -- activate/deactive vim.g.lazydev_enabled = false
    -- :LazyDev debug, :LazyDev lsp
    { 'folke/lazydev.nvim' }, -- lua dev, setup in my_lsp.lua

    -- { 'rafcamlet/nvim-luapad' }, -- lua dev scratchpad

    -- :lua vim.print(require('nvim-navic').is_available(0))
    -- :lua vim.print(require('nvim-navic').get_data())
    { 'SmiteshP/nvim-navic', requires = 'neovim/nvim-lspconfig' },

    --==completions
    -- C-x + C-n|p | C-f | C-k  buffer, filepaths, keywords
    -- C-x + C-l | C-s | C-t    lines, spell, thesaurus
    -- C-x + C-v | C-z | C-]    vim, stop, tags
    -- C-x + C-o                user function (omnifunction)
    -- C-x + C-u                user function (completefunc)
    -- C-x + C-d | C-i          macros, include paths
    -- Note: omnifunction or completefunc is typically used by plugin, so may not
    -- be available to user (here it is not due to usage of nvim-cmp).
    {
      'saghen/blink.cmp',
      lazy = false,
      version = '1.*', -- Pin to stable
      build = 'cargo build --release',
    },
  },

  --==cmd line completions (breaks cmdline visuals for :echo $<C-d>)
  --idea using AI: * for proprietary projects codecompanion.nvim with Claude
  --               * for open source projects GitHub Copilot
  --               * Claude or o1-preview on my codebase to get intent of code;
  --               validate to find issues and improvements
  -- { 'hrsh7th/cmp-cmdline' }, -- completions for :e, /

  --==macros
  -- { 'ecthelionvi/NeoComposer.nvim', dependencies = { 'kkharji/sqlite.lua' } }, -- idea for macros
  -- { "chrisgrieser/nvim-recorder" },
  -- think about yoinking the macro history parts
  -- { "AckslD/nvim-neoclip.lua" }, -- setup for macro history + storage (sqlite for persistent storage)?

  -- :Screenkey
  {
    'NStefan002/screenkey.nvim',
    lazy = false,
    branch = 'main',
    opts = {
      ---@module 'screenkey'
      ---@type screenkey.config
      clear_after = 300,
    },
  },

  -- default mappings: textobjects: ii, ai, goto: [i,]i
  -- no color support yet: https://github.com/nvim-mini/mini.nvim/issues/99
  { 'nvim-mini/mini.indentscope', config = function() require('mini.indentscope').setup {} end },

  -- gS
  { 'nvim-mini/mini.splitjoin', config = function() require('mini.splitjoin').setup {} end },

  -- idea, if annoying: lazy loads + mini config
  -- https://github.com/nikfp/nvim-config/blob/d4ae8c4f5cfe21df2f2146a9769db76490b7e76c/lua/plugins/lspconfig.lua#L11
  -- https://github.com/nikfp/nvim-config/blob/d4ae8c4f5cfe21df2f2146a9769db76490b7e76c/lua/plugins/lspconfig.lua#L232-L260
  -- ga no preview, gA preview
  { 'nvim-mini/mini.align', config = function() require('mini.align').setup {} end },

  -- text editing concepts
  -- :h text-objects
  -- :h operator
  -- :h .

  -- vi(,vi), va(,va) to select without/with () brackets repeat with i(,i),a(,a)
  -- vaq, for quotes, repeat with aq
  -- vab for various brackets, repeat with ab
  -- via for argument, ia to repeat
  -- vif for fn call, if to repeat, af for all fn
  -- 1aa_cc1 dd
  -- di_ delete inside, da_ delete also with
  -- di1 to delete inside digits
  -- da' ' to delete also with whitespace
  -- a,i main prefixes, an,in,al,il next last textobject, g[,g] movement
  -- (((( explicit move: van)in)al)il)
  -- cina/cila to modify fn args
  -- example: 2cina to modify 'bb' in 'f(aa, bb)'
  -- or leftwards: 2cila
  { 'nvim-mini/mini.ai', config = function() require('mini.ai').setup {} end },

  -- sa + motion/textobject + output id (to add), ie ( saiw) word -> (((word)))
  -- sd + input id (to find and delete), ie ( sd) ( ( ( word ) ) ) -> ( word )
  -- sr + input id (to find) + output id (to add), ie [ sr(]. :) ( ( ( word ) ) ) -> ( [[word]] )
  -- builtin surroundings: sdq,sdb: [{("' aa '")}] -> aa
  -- fn calls: saiwf fnname srff fun sdf: aa -> fnname(aa) -> fun(aa) -> aa
  -- default sd_ sd1 sd' ' 1aa_bb_cc1 dd -> 1aabbcc1 dd -> aabbcc dd ->aabbccdd
  -- sdn/srn, sdl/srl (sd/sr next, sd/sr left)
  -- [(  srn)]. :   (aa) (bb) -> [aa] (bb) -> [aa] [bb]
  -- surround with brackets, quotes, call etc
  -- adjust inner padding srn{{   }}: { a ={ b = {c} } }
  -- sf/F to find left/right surrounding, sh to highlight left/right surrounding
  -- selection + sa/sd/sr + key also works!
  { 'nvim-mini/mini.surround', config = function() require('mini.surround').setup() end },

  -- idea gm,gx,gsi conflicts
  -- g+<key> for operator
  -- g+<key>+<key> to act on current line
  -- gr to rename, gm to multiply/duplicate, gx to exchange
  -- griw w.w.       aa bb cc dd -> aa aa aa aa
  -- gmiw.. gmm gcc  ab -> abababababababab -> abababababababab\nabababababababab -> --abababababababab\nabababababababab
  -- gxiw w gxiw w.  aa bb cc dd -> bb cc aa dd
  -- gxx             bb cc aa dd
  -- g=ina .         [1 + 1, 2 +2] -> [2, 4]
  -- g== vim.lsp.get_clients({bufnr = 0}) -> content of vim.lsp.get_clients({bufnr = 0})
  -- ( gsin) (bb, dd, aa, cc) -> (aa, bb, cc, dd)
  -- gspi for sorting paragraph (same as :sort on paragraph selection vip)
  { 'nvim-mini/mini.operators', config = function() require('mini.operators').setup {} end },

  -- |[q|, |]q|, |[Q|, |]Q|, |[CTRL-Q|, |]CTRL-Q| mappings
  --   • brackets                     { :h ]}
  --   • [B .. ]B   |buffer-list|
  --   • [C .. ]C   |comment|,        [c,]c, used for diff
  --   • [D .. ]D   |diagnostics|
  --   • [F .. ]F   |file|
  --   • [I .. ]I   |indent|
  --   • [J .. ]J   |jump|
  --   • [L .. ]L   |location-list|
  --   • [M .. ]M                     [ :h ]m
  --   • [O .. ]O   |oldfile|
  --   • [Q .. ]Q   |quickfix|
  --   • [T .. ]T   |treesitter|
  --   • [U .. ]U   |undo|
  --   • [V .. ]V   |comment|         undocumented?
  --   • [W .. ]W   |window|
  --   • [Y .. ]Y   |yank|
  --   • |[q|, |]q|, |[Q|, |]Q|, |[CTRL-Q|, |]CTRL-Q| navigate through the |quickfix| list
  --   • |[l|, |]l|, |[L|, |]L|, |[CTRL-L|, |]CTRL-L| navigate through the |location-list|
  --   • |[t|, |]t|, |[T|, |]T|, |[CTRL-T|, |]CTRL-T| navigate through the |tag-matchlist|
  --   • |[a|, |]a|, |[A|, |]A| navigate through the |argument-list|
  --   • |[b|, |]b|, |[B|, |]B| navigate through the |buffer-list|
  {
    -- debug problem
    'nvim-mini/mini.bracketed',
    config = function()
      require('mini.bracketed').setup {
        comment = { suffix = 'v' }, -- verbose comment
        -- treesitter = { options = { add_to_jumplist = true } },
      }
    end,
  },

  -- usage in my_hydra.lua
  { 'nvim-mini/mini.move' },

  -- idea jj.nvim by core neovim contributor NicolasGB
  -- :lua print(vim.inspect(require('jj.cmd').log({ revisions = '@', raw_flags = { "--summary" } })))
  -- :lua print(vim.inspect(require('jj.diff')._backends))

  -- :Neogit
  -- :Neogit pull, push, commit
  -- interactive rebase, rewrite commit msg,
  -- squashing etc supported like magit
  -- leader gs,gc,go, q to close
  {
    'NeogitOrg/neogit',
    config = function()
      require('neogit').setup {
        filewatcher = {
          enabled = true,
        },
        disable_line_numbers = true,
        auto_refresh = false,
        console_timeout = 2000,
        auto_show_console = true,
      }
    end,
  },

  --gitsigns: [c, ]c, <l>hs/hu,hS/hR,hp(review),hb(lame),hd(iff),hD(fndiff),htb(toggle line blame),htd(toggle deleted) :Gitsigns toggle
  -- :Gitsigns show @~1
  -- initialized in .config/nvim/lua/my_gitsign.lua
  { 'lewis6991/gitsigns.nvim' },

  --:DiffviewOpen, :DiffviewClose/tabclose, :DiffviewFileHistory
  -- USAGE
  -- view
  -- * :DiffviewOpen origin/HEAD...HEAD --imply-local
  -- * :DiffviewFileHistory --range=origin/HEAD...HEAD --right-only --no-merges
  -- * :DiffviewFileHistory -g --range=stash
  -- * :DiffviewClose
  -- * https://github.com/dlyongemallo/diffview-plus.nvim/blob/main/USAGE.md
  -- * np, nextprev file tab,s-tab cycle
  -- * cycle through diffs for modified files and git rev
  -- merge tools
  -- * :DiffviewOpen during rebase/merge
  -- * :h copy-diffs, :h diffview-conflict-versions, :h diffview-actions-conflict_choose
  -- * target branch's version (OURS, left), to be merged branch (THEIRS, right).
  -- * unclear usage 2do OURS, 3do THEIRS, 1do BASE
  -- * hunk usage
  --   <leader>co: Choose OURS version of conflict.
  --   <leader>ct: Choose THEIRS version of conflict.
  --   <leader>cb: Choose BASE version of conflict.
  --   <leader>ca: Choose all versions of conflict (deletes markers leaving content)
  --   dx: Choose none of versions of conflict (delete conflict region).
  -- * review changes before committing
  --   git merge --no-commit --no-ff changes
  --   :DiffviewOpen
  { 'dlyongemallo/diffview-plus.nvim', version = '*' },

  -- idea { "axieax/urlview.nvim" } -- :Telescope urlview
  --requires = { "tpope/vim-repeat" },
  -- leap: s|S char1 char2 (<space>|<tab>)* label?
  -- leap: gs in all other windows on the tab page
  -- leap: enter repeats, tab reverses the motion
  -- (unused default breaks mini.surround) s|S char1 char2 <space>? (<space>|<tab>)* label?
  -- -|_ char1 char2 <space>? (<space>|<tab>)* label?
  -- idea figure out better keymap
  { url = 'https://codeberg.org/andyg/leap.nvim' },
  -- repeat action not yet supported

  -- Remote editing
  -- nvim oil-ssh://[username@]hostname[:port]/[path]
  -- g? help, <CR>|C-s|C-h select +[vsplit|split, C-p preview, C-c close, C-l refresh,
  -- - parent, _ open cwd, ` cd, ~ tcd, g. toggle hidden
  { 'stevearc/oil.nvim' }, -- my_oil.lua
  { 'stevearc/conform.nvim' }, -- my_fmt.lua
  -- fn overview window with jumps etc
  -- deactivate until NixOS 26-05
  -- { 'stevearc/aerial.nvim' }, -- my_aerial.lua
  { 'nvimtools/hydra.nvim' }, -- my_hydra.lua

  -- crs coerce to snake_case
  -- crm MixedCase = PascalCase
  -- crc camelCase
  -- cru UPPER_CASE cru
  -- cr- dash-case
  -- cr. dot.case
  -- missing handling of custom user prefixes for: m_MemberVar, eMember, sStruct
  { 'tpope/vim-abolish' }, -- { 'text-case.nvim' },

  { 'NvChad/nvim-colorizer.lua', config = function() require('colorizer').setup() end },

  --==taskrunner
  { 'stevearc/overseer.nvim', opts = {}, dev = false },
  -- { 'monaqa/dial.nvim' }, --idea
  -- { 'andymass/vim-matchup' }, --idea
  -- gm, M to mark word/region, M delete word
  -- g!M matches only full word
  -- do stuff, r, e etc
  -- press M or C-b to finish editing record and go forward/backward
  -- keep pressing M or C-b to reapply changes in selection
  -- press <CR> to mark match at cursor ignored
  -- navigate without changing with C-j, C-k
  -- ga: change all occurrences
  -- idea handroll debugger control for gdb via server and pipe stuff to buffer
  -- idea command to extract debug points out of gdb (visualize should work fine)
  -- buffer manipulation + project search

  --==bufferactions
  -- :Minivisits
  -- { 'nvim-mini/mini.visits' },
  -- idea once i do repeated testing: add terminal functionality based on now numerous tutorials
  --
  -- blockers of harpoon2 mentioned in my_harpoon.lua
  -- { 'ThePrimeagen/harpoon', branch = 'harpoon2' }
  -- { 'matu3ba/harpoon', dev = false }, -- <l> or ; [m|c|s]key=[j|k|l|u|i] mv|mc|mm, :CKey, :CCmd
  -- { 'ThePrimeagen/harpoon' }, -- <l> or ; [m|c|s]key=[j|k|l|u|i] mv|mc|mm, :CKey, :CCmd
  -- { 'matu3ba/libbuf.nvim', dev = false },
  -- any benchmark against nvim-telescope/telescope-fzf-native.nvim ?
  -- any way to place results in buffer?
  -- git clone https://github.com/jake-stewart/jfind && cd jfind && cmake -S . -B build && cd build && make -j$(nproc) && sudo make install
  -- ctrl-e, ctrl-a, ctrl-w, ctrl-f, ctrl-b for editing navigation, ctrl-p and ctrl-n for history.

  { 'matu3ba/project.nvim', branch = 'main', lazy = true, dev = true },
  { 'matu3ba/pathconv.nvim', branch = 'main', lazy = true, dev = true },

  --==finder
  -- solution: use replacement with lower latency and higher throughput
  -- minimal and opinionated, not a lot integrations
  -- { 'jake-stewart/jfind.nvim', branch = '2.0' },
  -- huge monorepo search, enormous memory waste due to live index and other design shortcomings
  -- { 'dmtrKovalenko/fff.nvim' },

  -- { 'ibhagwan/fzf-lua',
  --   ---@module "fzf-lua"
  --   ---@type fzf-lua.Config|{}
  --   opts = { 'max-perf' }
  -- },
  { 'ibhagwan/fzf-lua' },

  --<leader> prefix t
  -- problem: design and lua does not scale https://github.com/nvim-telescope/telescope.nvim/issues/647
  -- telescope plans to drop plenary dependency https://github.com/nvim-telescope/telescope.nvim/issues/2552
  { 'nvim-telescope/telescope.nvim', dependencies = { 'nvim-lua/plenary.nvim' } }, -- deprecated
  { 'natecraddock/telescope-zf-native.nvim', lazy = false }, -- simpler algorithm for matching
  -- { "nvim-telescope/telescope-fzf-native.nvim", build = "make", lazy = false }, -- 1.65x speed of fzf
  -- Telescope gh issues author=windwp label=bug search=miscompilation
  -- { 'nvim-telescope/telescope-github.nvim' }, --Telescope gh issues|pull_request|gist|run
  -- <leader>fd file search by directory, <leader>fs forwardIntoDir searchstring
  --broken with https://github.com/princejoogie/dir-telescope.nvim/issues/6
  --{ "princejoogie/dir-telescope.nvim", config = function() require("dir-telescope").setup({hidden = false,respect_gitignore = false,}) end, },

  --==lint
  { url = 'https://codeberg.org/mfussenegger/nvim-lint.git' }, -- my_lint.lua

  --{ "neomake/neomake" } -- get useful comments for code semantics
  --==Organization
  -- ideas
  -- - ascii boxing
  -- - dot repetition
  -- - mini.move box movements https://github.com/nvim-mini/mini.nvim/issues/838
  -- * ascii mode, see https://github.com/jbyuki/venn.nvim/issues/27
  -- * inline text spacing adjustments
  -- hydra venn extended: <l>ve
  -- hydra venn ascii: <l>va
  -- set ve=all,:VBox or press f,HJKL,set ve=
  -- { 'jbyuki/ntangle.nvim' },

  -- more functionality + tutorial
  -- idea once i do more formal modeling: https://github.com/vim-scripts/DrawIt slop-code lua translation
  -- for personal use and/or venn.nvim
  -- https://www.baeldung.com/linux/vim-drawit-ascii-diagrams
  -- { 'jbyuki/venn.nvim', dev = false },

  -- :Telescope builtin.keymaps
  { 'folke/which-key.nvim', config = function() require('which-key').setup() end },

  -- markdown live preview via :RenderMarkdown enable/disable
  {
    'MeanderingProgrammer/render-markdown.nvim',
    ---@module 'render-markdown'
    ---@type render.md.UserConfig
    opts = {
      completions = { lsp = { enabled = true } },
    },
  },

  -- open files from a neovim terminal buffer in your current neovim instance instead of a nested one.
  -- reuse some lua socket code?
  -- https://github.com/willothy/flatten.nvim

  -- { 'registers.nvim' },

  -- remote work without sshfs and vanilla editor: chipsenkbeil/distant.nvim

  -- lua hacking
  -- chrigieser/nvim-genghis convenience file operations in lua

  --'nvim-telescope/telescope-dap.nvim',
  { 'rcarriga/nvim-dap-ui', dependencies = { 'mfussenegger/nvim-dap', 'nvim-neotest/nvim-nio' } },
  { 'theHamsta/nvim-dap-virtual-text' },
  -- nvim-dap
  -- nvim-dap-ui
  -- nvim-dap-virtual-text
  -- :GdbStart gdb -tui exec, :GdbStart gdb -tui --args exec arg1 ..,
  -- :GdbStart gdb -tui -x SCRIPT exec
  -- :Gdb command
  -- <f4>   Until                        (`:GdbUntil`)
  -- <f5>   Continue                     (`:GdbContinue`)
  -- <f6>   Reverse-Next                 (`:idea`), idea
  -- <f7>   Reverse-Step                 (`:idea`), idea
  -- <f10>  Next                         (`:GdbNext`)
  -- <f11>  Step                         (`:GdbStep`)
  -- <f12>  Finish                       (`:GdbFinish`)
  -- <f8>   Toggle breakpoint            (`:GdbBreakpointToggle`)
  -- <c-p>  Frame Up                     (`:GdbFrameUp`)
  -- <c-n>  Frame Down                   (`:GdbFrameDown`)
  -- <f9> NORMAL: Eval word under cursor (`:GdbEvalWord`)
  --      VISUAL: Eval the range         (`:GdbEvalRange`)
  -- see nvimgdb#GlobalInit() for commands and lua functions like NvimGdb.i():send('f')
  -- hover, goto frame, exit + edit history with latest debug point action
  -- saved in file with increased number, default to latest number on selection
  -- idea: build your own mouse hover? (use f9 to print locals instead of auto)
  -- idea: scratch window for gdb history, awaiting response https://github.com/sakhnik/nvim-gdb/issues/177
  -- https://github.com/neovim/neovim/wiki/FAQ#debug
  -- enable coredumps: ulimit -c unlimited
  -- if needed: systemd-coredump
  -- coredumpctl -1 gdb
  --2>&1 coredumpctl -1 gdb | tee -a bt.txt
  -- gdb "reverse debugging"
  -- * set record full insn-number-max unlimited
  -- * continue, record
  -- * revert-next, reverse-step
  -- gdb server
  -- * gdbserver :666 build/bin/nvim 2> gdbserver.log
  -- * gdb build/bin/nvim -ex 'remote localhost:666'
  -- more severe issues with stability (editor becomes completely unresponsive) :-( )
  --{ 'sakhnik/nvim-gdb' } -- idea: fix https://github.com/sakhnik/nvim-gdb/issues/177

  -- doesnt work for me
  -- { "chomosuke/term-edit.nvim", lazy = false, version = "1.*" },

  -- commonly known JSON file formats: schemastore.nvim
  -- toggleterm.nvim

  -- nvim-treesitter
  -- nvim-treesitter-context
  -- nvim-treesitter-textobjects (https://github.com/nvim-treesitter/nvim-treesitter-textobjects)
  -- nvim-treesitter-textsubjects
  --==treesitter
  -- .config/nvim/lua/my_treesitter.lua
  -- replacement without perf issues for context.vim would be great
  -- { 'nvim-treesitter/nvim-treesitter', build = ':TSUpdate' },
  -- { 'mizlan/iswap.nvim' }, --:Iswap, as mapping :ISwapWith
  -- block-wise movement and file-local replacements
  -- { 'nvim-treesitter/nvim-treesitter-refactor' },
  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    enabled = vim.fn.has 'nvim-0.12' == 1,
    lazy = false,
    build = function()
      -- or build = ':TSUpdate',
      vim.env.CC = 'zig cc'
      vim.env.CXX = 'zig c++'
      require('nvim-treesitter').update():wait(300000)
    end,
  },

  -- non-treesitter functionality unnecessary since nvim 0.10
  -- { 'numToStr/Comment.nvim', config = function() require('Comment').setup() end },
  -- deprecated since nvim 0.10
  -- { 'ojroques/nvim-osc52', config = function() require('osc52').setup() end }, ---=key

  -- idea https://phelipetls.github.io/posts/async-make-in-nvim-with-lua/
  -- https://stackoverflow.com/questions/60866833/vim-compiling-a-c-program-and-displaying-the-output-in-a-tab
  -- try https://github.com/cipharius/kakoune-arcan
  -- idea https://super-cress-98d.notion.site/Run-zig-test-in-neovim-cde72b0634b449bc815211c6ca1032a4
  -- idea keybindings for sending to terminal to gdb

  -- telescope-dap.nvim
  -- telescope-symbols.nvim
  -- telescope-ui-select.nvim
  -- text-case.nvim
}

--fugitive <leader> [gs|g2|g3|p2|p3]
-- best shortcuts and brief usage
-- 1. :Git, =(toggle),-(),o(),v()
-- 2. reach the last commit that has touched the current file :Gedit !.
-- 3. :Gvdiffsplit!
-- goto conflict [c, ]c
-- On rebase file (mid, buffer has no number): :diffget left(2), right(3) [from git rebase 2] on branch 3
-- On left file (2): :diffput filename to put current se(le)ction into rebase file, otherwise use the right one(3) + vice versa
-- Faster one without selection: dp (diffput), do (diffget) does only work in 2 file diffs
-- Once done: C-w,C-o, :GWrite, :Git commit
-- SHENNANIGAN: ls! still shows hidden buffers
-- see also https://jeancharles.quillet.org/posts/2022-03-02-Practical-introduction-to-fugitive.html
-- { 'tpope/vim-fugitive' },
