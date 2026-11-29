local has_fzf, fzf = pcall(require, 'fzf-lua')
if not has_fzf then return end

fzf.setup {
  'max-perf',
  grep = {
    -- force plain text from rg, so untrusted file contents never mix ANSI codes
    rg_opts = '--column --line-number --no-heading --color=never --smart-case --max-columns=4096 -e',
    fzf_opts = {
      ['--ansi'] = false,
    },
  },
}

fzf.register_ui_select()
