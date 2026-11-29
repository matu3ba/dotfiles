--! Lsp config
-- luacheck: globals vim
-- luacheck: no max line length
-- get logs :lua =require('vim.lsp.log').get_filename()
-- :help lspconfig-all

-- lsp protocol
-- 1. file opened in editor -> editor supposed to inform server about changes to
-- document. Builtin neovim client do that. How exactly file stored on disk
-- not important in that case.
-- SHENNANIGAN no plumbing API in neovim to do low-level fixup tasks
-- SHENNANIGAN lsp offers not a lot control
-- SHENNANIGAN neovim api is not great either with important things missing like
-- silent mode/quiet mode for non-errors

local aucmd_lsp = vim.api.nvim_create_augroup('aucmds_lsp', { clear = true })

-- clangd
-- ziggy     https://github.com/kristoff-it/ziggy
-- supermd   https://github.com/kristoff-it/supermd
-- superhtml https://github.com/kristoff-it/superhtml
-- tofu-ls   https://github.com/opentofu/tofu-ls

-- redhat-developer/yaml-language-server
-- k8s: yamlls + b0o/SchemaStore.nvim
-- helm: yamlls + mrjosh/helm-ls
-- CRDs: datreeio/CRDs-catalog
-- in-house CRDs: openapi2jsonschema && kubectl get crds -o json
-- no one really uses: rxbn/kube-schema.nvim
-- no one really uses: https://github.com/diogo464/kubernetes.nvim
-- https://oneuptime.com/blog/post/2026-02-09-kubeconform-validate-manifests/view

--==LspInstallationsAndUsage

-- pip(x) install --upgrade ruff
-- npm install --save-dev --save-exact @biomejs/biome
-- git clone https://github.com/biomejs/biome
-- cargo install just
-- just install-tools
-- BIOME_VERSION=0.0.1 cargo build --bin biome --release

-- Manual (nvim-lsp name -- mason name):
-- 'bashls', -- 'bash-language-server'
-- 'biome' -- 'biome'
-- 'jedi_language_server', -- 'jedi-language-server' prefer ruffs server
-- 'clangd', -- 'clangd'
-- 'lemminx', -- 'lemminx'
-- 'omnisharp' --  'omnisharp'
-- 'texlab' -- 'texlab'
-- 'tofu_ls' --  'tofu-ls'
-- 'ty' -- 'ty'
--
-- pip3 install -U --user jedi-language-server
-- pipx install jedi-language-server

-- must not use MasonInstall, not sure if MasonUpdate also breaks things
-- lsp.ensure_installed {
--   ---@diagnostic disable
--   ---@diagnostic enable
--   -- optionally with postfix disable:doesNotExist
--   -- 'lua_ls', --lua-language-server, lua_ls
--   -- 'neocmake', -- neocmakelsp
-- }

-- omnisharp needs also idea

--==PluginChecks

-- show loaded configs :lua =vim.lsp.config._configs
-- :help lspconfig-all
local has_lspconfig, _ = pcall(require, 'lspconfig')
if not has_lspconfig then
  print 'Please install neovim/nvim-lspconfig'
  return
end

local has_lazydev, lazydev = pcall(require, 'lazydev')
if not has_lazydev then
  print 'Please install folke/lazydev.nvim'
  return
end

local has_blink, blink = pcall(require, 'blink.cmp')
if not has_blink then
  print 'Please install Saghen/blink.cmp'
  return
end

-- :lua vim.print(require('nvim-navic').is_available(0))
-- :lua vim.print(require('nvim-navic').get_data())
local has_navic, navic = pcall(require, 'nvim-navic')
if not has_navic then
  print 'Please install SmiteshP/nvim-navic'
  return
end

--==LspConfigurations

lazydev.setup {
  library = {
    -- Load luvit types when the `vim.uv` word is found
    { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
    'nvim-dap-ui',
  },
  -- stylua: ignore start
  enabled = function(root_dir)
    -- vim.print(root_dir) -- DEBUG
    return (vim.g.lazydev_enabled == nil or vim.g.lazydev_enabled)
      and (not vim.uv.fs_stat(root_dir .. '/.luarc.json'))
  end,
  -- stylua: ignore end
}

local common_capabilities = blink.get_lsp_capabilities()
local common_on_attach = function(client, bufnr)
  if client.server_capabilities.documentSymbolProvider then
    -- vim.print 'nav attaching..' -- DEBUG
    navic.attach(client, bufnr)
  end
end
-- vim.print('capabilities:', capabilities) -- DEBUG

-- idea https://www.reddit.com/r/neovim/comments/17j0p58/clangd_lsp_for_header_files_as_well_as_source_code/
-- SHENNANIGAN clang-fmt header reordering enabled by default in the LLVM and Chromium styles
-- clang-tidy background index clang-fmt? cross file rename
-- traverses parent dir up to find yaml file .clangd
-- CompileFlags:
--   Add: [-std=c++20]

-- nx is technically not a good solution, for example due to no security descriptions
-- alternatives to biome by startup void offering cloud integration and tools vite, vitest, rolldown: oxc
vim.lsp.config('biome', { capabilities = common_capabilities, on_attach = common_on_attach })
vim.lsp.config('clangd', { capabilities = common_capabilities, on_attach = common_on_attach })
vim.lsp.config('julials', { capabilities = common_capabilities, on_attach = common_on_attach })
vim.lsp.config('omnisharp', { capabilities = common_capabilities, on_attach = common_on_attach })
vim.lsp.config('ruff', { capabilities = common_capabilities, on_attach = common_on_attach })
-- capabilities ~= nil xor error
vim.lsp.config('rust_analyzer', { capabilities = common_capabilities, on_attach = common_on_attach })
vim.lsp.config('superhtml', { capabilities = common_capabilities, on_attach = common_on_attach })
vim.lsp.config('tofu_ls', { capabilities = common_capabilities, on_attach = common_on_attach })
vim.lsp.config('ty', { capabilities = common_capabilities, on_attach = common_on_attach })
-- .config/zls.json https://raw.githubusercontent.com/zigtools/zls/master/schema.json
vim.lsp.config('zls', { capabilities = common_capabilities, on_attach = common_on_attach })

vim.lsp.enable 'biome'
vim.lsp.enable 'clangd'
vim.lsp.enable 'julials'
vim.lsp.enable 'omnisharp'
vim.lsp.enable 'ruff'
vim.lsp.enable 'rust_analyzer'
vim.lsp.enable 'superhtml'
vim.lsp.enable 'tofu_ls'
vim.lsp.enable 'ty'
vim.lsp.enable 'zls'

-- https://sookocheff.com/post/vim/neovim-java-ide/
-- https://javadev.org/devtools/ide/neovim/lsp/
-- https://github.com/neovim/nvim-lspconfig/issues/2386
-- https://stackoverflow.com/questions/74844019/neovim-setting-up-jdtls-with-lsp-zero-mason
-- https://github.com/mfussenegger/nvim-jdtls
-- https://www.reddit.com/r/neovim/comments/12ki16d/java_lsp_for_jdk_11/
-- https://langserver.org/, only support one https://github.com/eclipse-jdtls/eclipse.jdt.ls

-- vim.lsp.config('lspconfig', {
--   cmd = { "docker", "run", "--rm", "-i", "https://hub.docker.com/r/docker/lsp", "--stdio" }
-- }

vim.lsp.config('texlab', {
  capabilities = common_capabilities,
  on_attach = common_on_attach,
  settings = {
    texlab = {
      build = {
        --args = { '-pdflatex=lualatex', '-pdf', '-interaction=nonstopmode', '-synctex=1', '%f' }
        --args = { '-pdflatex=lualatex', '-pdf', '-interaction=nonstopmode', '-synctex=1', '-outdir=build', 'main.tex' }
        args = { '-pdf', '-interaction=nonstopmode', '-synctex=1', '-outdir=build', '%f' },
      },
      latexFormatter = 'none',
    },
  },
})
vim.lsp.enable 'texlab'

-- vim.lsp.config('lua_ls', {
--   on_attach = common_on_attach,
--   on_init = function(client)
--     if client.workspace_folders == nil or client.workspace_folders[1] == nil then return false end
--     local path = client.workspace_folders[1].name -- neovim config dir
--     -- Debug common problems
--     -- vim.print(client.config.settings)
--     -- :lua local file = assert(io.open("tmpfile123", "a")); file:write(vim.inspect(client.config.settings) .. "\n"); file:close()
--
--     -- :lua print(client.workspace_folders[1].name .. "\n")
--     -- :lua print(tostring(not vim.uv.fs_stat(client.workspace_folders[1].name..'/.luarc.json')) .. "\n")
--     -- :lua print(tostring(not vim.uv.fs_stat(client.workspace_folders[1].name..'/.luarc.jsonc')) .. "\n")
--
--     if not vim.uv.fs_stat(path .. '/.luarc.json') and not vim.uv.fs_stat(path .. '/.luarc.jsonc') then
--       -- vim.print("special client setup")
--       client.config.settings = vim.tbl_deep_extend('force', client.config.settings.Lua, {
--         -- cmd = { sumneko_binary, "--logpath", "$HOME/.cache/lua-language-server/", "--metapath", "$HOME/.cache/lua-language-server/meta/"}
--         diagnostics = {
--           globals = { 'vim' }, -- does not work and "$HOME/.cache/lua-language-server/" does not exist
--         },
--         runtime = {
--           version = 'LuaJIT',
--         },
--         workspace = {
--           library = { vim.env.VIMRUNTIME },
--           -- or pull in all of 'runtimepath'. NOTE: this is a lot slower
--           -- library = vim.api.nvim_get_runtime_file("", true),
--           checkThirdParty = false,
--         },
--       })
--
--       client.notify('workspace/didChangeConfiguration', { settings = client.config.settings })
--     end
--     return true
--   end,
-- })

-- env VIMRUNTIME=(nvim --headless -c 'echo $VIMRUNTIME' -c 'qa' 2>&1) emmylua_check --warnings-as-errors .
-- VIMRUNTIME=(nvim --headless -c 'echo $VIMRUNTIME' -c "qa" 2>&1) emmylua_check --warnings-as-errors .

-- vim.lsp.config('emmylua_ls', { capabilities = common_capabilities, on_attach = common_on_attach })
-- vim.lsp.config('emmylua_ls', {
--   on_init = function(client)
--     -- If the workspace has its own emmylua_ls/lua_ls config file, defer to it.
--     if client.workspace_folders then
--       local path = client.workspace_folders[1].name
--       if path ~= vim.fn.stdpath 'config' and (vim.uv.fs_stat(path .. '/.emmyrc.json') or vim.uv.fs_stat(path .. '/.luarc.json')) then client.config.settings = {} end
--     end
--   end,
--   capabilities = common_capabilities,
--   on_attach = common_on_attach,
--   settings = {
--     emmylua = {
--       runtime = { version = 'LuaJIT' },
--       diagnostics = { globals = { 'vim' } },
--       workspace = {
--         library = {
--           vim.env.VIMRUNTIME,
--           -- For LSP Settings Type Annotations: https://github.com/neovim/nvim-lspconfig#lsp-settings-type-annotations
--           vim.api.nvim_get_runtime_file('lua/lspconfig', false)[1],
--         },
--         -- Or pull in all of 'runtimepath'. May be slower!
--         -- library = vim.api.nvim_get_runtime_file('', true),
--       },
--     },
--   },
-- })
vim.lsp.config('emmylua_ls', {
  on_init = function(client)
    if client.workspace_folders then
      local path = client.workspace_folders[1].name
      if vim.uv.fs_stat(path .. '/.emmyrc.json') or vim.uv.fs_stat(path .. '/.luarc.json') then client.config.settings = {} end
    end
  end,
  capabilities = common_capabilities,
  on_attach = common_on_attach,
  settings = {
    emmylua = {
      runtime = { version = 'LuaJIT' },
      diagnostics = { globals = { 'vim' } },
      workspace = {
        library = { vim.env.VIMRUNTIME },
      },
    },
  },
})
vim.lsp.enable 'emmylua_ls'

vim.lsp.config('nil', {
  cmd = { 'nil' },
  capabilities = common_capabilities,
  on_attach = common_on_attach,
  settings = {
    ['nil'] = {
      formatting = {
        command = { 'nixfmt' },
      },
      nix = {
        -- Prevents excessive processing by targeting specific inputs
        maxMemoryMB = 2048,
        flake = {
          autoArchive = true,
          autoEvalInputs = false, -- Skips heavy evaluation maps
        },
      },
    },
  },
  filetypes = { 'nix' },
})
vim.lsp.enable 'nil'

--==Keybindings
vim.api.nvim_create_autocmd('LspAttach', {
  group = aucmd_lsp,
  callback = function(ev)
    -- Enable completion triggered by <c-x><c-o>
    vim.bo[ev.buf].omnifunc = 'v:lua.vim.lsp.omnifunc'

    -- Buffer local mappings.
    -- See `:help vim.lsp.*` for documentation on any of the below functions
    local opts = { buffer = ev.buf }
    -- vim.keymap.set('n', 'gD', vim.lsp.buf.declaration, opts)
    -- vim.keymap.set('n', '<C-k>', vim.lsp.buf.signature_help, opts)

    -- unclear if needed or not, works
    --==defaults
    -- see my_keymaps.lua for gO
    -- vim.keymap.del('v', 'gra') -- '<leader>ra'
    -- vim.keymap.del('n', 'gra') -- '<leader>rd'
    -- vim.keymap.del('n', 'gri') -- '<leader>ri'
    -- vim.keymap.del('n', 'grn') -- '<leader>rn'
    -- vim.keymap.del('n', 'grr') -- '<leader>rr'

    vim.keymap.set('n', '<leader>O', vim.lsp.buf.document_symbol, opts)
    vim.keymap.set('n', '<leader>rD', vim.lsp.buf.declaration, opts)
    vim.keymap.set('n', '<leader>ra', vim.lsp.buf.code_action, opts)
    vim.keymap.set('n', '<leader>rd', vim.lsp.buf.implementation, opts)
    vim.keymap.set('n', '<leader>ri', vim.lsp.buf.definition, opts)
    vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename, opts)
    vim.keymap.set('n', '<leader>rr', vim.lsp.buf.references, opts)
    vim.keymap.set('n', 'K', vim.lsp.buf.signature_help, opts)

    -- switch source header in same folder: map <F4> :e %:p:s,.h$,.X123X,:s,.cpp$,.h,:s,.X123X$,.cpp,<CR>
    -- LspClangdSwitchSourceHeader requires compile_commands.json or compile_flags.txt, otherwise clangd single-file mode
    vim.keymap.set('n', '<leader>sh', ':LspClangdSwitchSourceHeader<CR>', opts) -- switch header_source

    --==provided with mini.bracketed
    -- vim.keymap.set('n', '[e', function() vim.diagnostic.goto_prev() end, opts) -- next error
    -- vim.keymap.set('n', ']e', function() vim.diagnostic.goto_next() end, opts) -- previous error

    -- stylua: ignore start
    vim.keymap.set('n', '<leader>rf', function()
      local picked = false
      vim.lsp.buf.code_action({
        apply = true,
        context = {
          only = { "source.fixAll" },
        },
        filter = function()
          if picked then
            return false
          end
          picked = true
          return true
        end,
      })
    end, opts)
    -- stylua: ignore end

    -- vim.keymap.set('n', 'grf', function()
    --   vim.lsp.buf.code_action {
    --     -- type annotation for missing field diagnostics is wrong, because its optional
    --     context = { only = { 'source.fixAll' } },
    --     apply = true,
    --   }
    -- end, opts)

    -- vim.keymap.set('n', '<leader>hi', function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({})) end, opts)
    -- defaults with neovim release 10.0
    -- vim.keymap.set('n', 'K', vim.lsp.buf.hover, opts)
    vim.keymap.set('n', '<leader>wa', vim.lsp.buf.add_workspace_folder, opts)
    vim.keymap.set('n', '<leader>wr', vim.lsp.buf.remove_workspace_folder, opts)
    vim.keymap.set('n', '<leader>wl', function() print(vim.inspect(vim.lsp.buf.list_workspace_folders())) end, opts)
    vim.keymap.set('n', '<leader>ws', function() vim.lsp.buf.workspace_symbol() end, opts) -- view workspace symbols
    vim.keymap.set('n', '<leader>wf', function() vim.diagnostic.open_float() end, opts)
    vim.keymap.set('n', '<leader>D', vim.lsp.buf.type_definition, opts)
    vim.keymap.set('n', '<leader>ql', function() vim.diagnostic.setloclist() end, opts) -- buffer diagnostics to location list
    vim.keymap.set('n', '<leader>qf', function() vim.diagnostic.setqflist() end, opts) -- all diagnostics to quickfix list
    -- vim.keymap.set('n', '<leader>fo', function() vim.lsp.buf.formatting() end, opts) -- formatting
    -- vim.keymap.set('n', '<leader>f', function()
    --   vim.lsp.buf.format { async = true }
    -- end, opts)
    -- vim.keymap.set('n', '<leader>re', function() vim.cmd#'LspRestart' end', opts) -- restart lsp
  end,
})

-- vim.api.nvim_create_autocmd('FileType', {
--   group = aucmd_lsp,
--   pattern = 'ziggy',
--   callback = function()
--     vim.lsp.start {
--       name = 'Ziggy LSP',
--       cmd = { 'ziggy', 'lsp' },
--       root_dir = vim.uv.cwd(),
--       flags = { exit_timeout = 1000, debounce_text_changes = 150 },
--     }
--   end,
-- })

-- vim.api.nvim_create_autocmd('FileType', {
--   group = aucmd_lsp,
--   pattern = 'ziggy_schema',
--   callback = function()
--     vim.lsp.start {
--       name = 'Ziggy LSP',
--       cmd = { 'ziggy', 'lsp', '--schema' },
--       root_dir = vim.uv.cwd(),
--       flags = { exit_timeout = 1000, debounce_text_changes = 150 },
--     }
--   end,
-- })

-- vim.api.nvim_create_autocmd('FileType', {
--   group = aucmd_lsp,
--   pattern = 'superhtml',
--   callback = function()
--     vim.lsp.start {
--       name = 'SuperHTML LSP',
--       cmd = { 'superhtml', 'lsp' },
--       root_dir = vim.uv.cwd(),
--       flags = { exit_timeout = 1000, debounce_text_changes = 150, },
--     }
--   end,
-- })

--==CompleterSetup
-- unfortunately bang commands like :!echo "asdasd" hang at :!e....
blink.setup {
  appearance = {
    use_nvim_cmp_as_default = true,
    nerd_font_variant = 'mono',
  },
  keymap = {
    preset = 'default',
    -- Tab should only be used, if completion is active, otherwise it should
    -- be available for indentation.
    ['<Tab>'] = {},
    ['<S-Tab>'] = {},
    -- ['<C-space>'] = { 'accept', 'fallback' },
    -- ['<C-y>'] = { 'select_and_accept' },
    -- ['<C-d>'] = { 'show', 'show_documentation', 'hide_documentation' },
    -- ['<CR>'] = { 'accept', 'fallback' },
  },
  sources = {
    -- snippets utilizes snippets from ~/.config/nvim/snippets/
    default = { 'lsp', 'path', 'snippets', 'buffer', 'lazydev' },
    providers = {
      -- dont show LuaLS require statements when lazydev has items
      -- lsp = { fallback_for = { 'lazydev' } },
      lazydev = { name = 'LazyDev', module = 'lazydev.integrations.blink' },
    },
  },
  -- default trigger = {},
  -- default windows = {},
  -- experimental brackets support
  -- completion = {
  --   accept = {
  --     auto_brackets = { enabled = true },
  --   },
  -- },
  -- experimental signatures support
  -- signature = { enabled = true },
}

--==Snippets
-- snippets = {
--
--   name = 'Snippets',
--   module = 'blink.cmp.sources.snippets',
--   min_keyword_length = 2,
--   score_offset = 3,
--
--   opts = {
--     friendly_snippets = true,
--     search_paths = { vim.fn.stdpath('config') .. '/snippets' },
--     global_snippets = { 'all' },
--     extended_filetypes = {},
--     ignored_filetypes = {},
--   }
--
-- },
--
-- keymap = {
--
--   ['<return>'] = { 'accept', 'fallback' },
--   ['<C-d>'] = { 'show', 'show_documentation', 'hide_documentation' },
--
--   ['<C-p>'] = { 'select_prev', 'fallback' },
--   ['<C-n>'] = { 'select_next', 'fallback' },
--
--   ['<Tab>'] = { 'snippet_forward', 'fallback' },
--   ['<S-Tab>'] = { 'snippet_backward', 'fallback' },
--
-- },

-- cmp.setup {
--   mapping = {
--     ['<C-leader>'] = cmp.mapping.complete(),
--     ['<C-y>'] = cmp.mapping.confirm { select = true },
--     ['<C-e>'] = cmp.mapping.abort(),
--     ['<C-u>'] = cmp.mapping.scroll_docs(-4),
--     ['<C-d>'] = cmp.mapping.scroll_docs(4),
--     ['<C-n>'] = cmp.mapping(cmp.mapping.select_next_item()), -- needed for unknown reasons
--     ['<C-p>'] = cmp.mapping(cmp.mapping.select_prev_item()),
--     -- C-b (back) C-f (forward) for snippet placeholder navigation. not working?
--     -- ['<C-t>'] = cmp.mapping.complete({
--     --     config = {
--     --       sources = {
--     --         { name = 'tags' },
--     --       }
--     --     }
--     -- })
--     -- No selection annoyance (= 1 less keypress)
--     --['<CR>'] = cmp.mapping.confirm { -- Accept currently selected item.
--     --  behavior = cmp.ConfirmBehavior.Replace,
--     --  select = true,
--     --},
--   },
--
--   snippet = {
--     expand = function(args) vim.snippet.expand(args.body) end,
--   },
--   sources = {
--     { name = 'path' },
--     { name = 'nvim_lsp_signature_help' },
--     { name = 'nvim_lsp', keyword_length = 3 },
--     {
--       name = 'buffer',
--       keyword_length = 5,
--       option = {
--         get_bufnrs = function() return vim.api.nvim_list_bufs() end,
--       },
--     },
--   },
--   -- window = {
--   -- },
-- }
-- cmp.setup.cmdline(':', {
--   mapping = cmp.mapping.preset.cmdline(),
--
--   sources = cmp.config.sources {
--     { name = 'cmdline' },
--   },
--   matching = { disallow_symbol_nonprefix_matching = false },
-- })

-- incomplete workaround C-y for confirmation in cmd-cmpline not working
-- https://github.com/hrsh7th/nvim-cmp/issues/692
-- missing: accept should trigger the next completion
--vim.api.nvim_set_keymap('c', '<C-y>', '', {
--    callback = function()
--        cmp.confirm({ select = true })
--        -- neither working (not even adding space to complete incorrectly):
--        -- cmp.mapping.complete()
--    end,
--})
