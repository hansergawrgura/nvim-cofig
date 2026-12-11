local function load_plugin(spec)
  local ok, err = pcall(vim.pack.add, { spec }, { confirm = false })
  if not ok then
    vim.notify(tostring(err), vim.log.levels.WARN)
  end
  return ok
end

if vim.g.local_skip_plugins ~= 1 then
  if load_plugin({ src = 'https://github.com/windwp/nvim-autopairs' }) then
    require('nvim-autopairs').setup({})
  end
  if load_plugin({
    src = 'https://github.com/Saghen/blink.cmp',
    version = 'v1.10.2',
  }) then
    local blink = require('blink.cmp')
    blink.setup({
      keymap = {
        preset = 'enter',
        ['<Tab>'] = { 'select_next', 'snippet_forward', 'fallback' },
        ['<S-Tab>'] = { 'select_prev', 'snippet_backward', 'fallback' },
      },
      fuzzy = { implementation = 'lua' },
      cmdline = { enabled = false },
      completion = {
        list = { selection = { preselect = true, auto_insert = false } },
        menu = {
          border = 'rounded',
          max_height = 8,
          draw = {
            gap = 2,
            columns = { { 'label' }, { 'kind' } },
            components = {
              label = { width = { max = 42 } },
            },
          },
        },
        documentation = {
          auto_show = true,
          auto_show_delay_ms = 350,
          window = { border = 'rounded', max_width = 58, max_height = 14 },
        },
      },
      sources = {
        default = { 'lsp', 'path', 'snippets', 'buffer' },
        per_filetype = {
          c = { 'lsp', 'tags', 'path', 'buffer' },
          cpp = { 'lsp', 'tags', 'path', 'buffer' },
        },
        providers = {
          tags = { name = 'Tags', module = 'config.blink_tags', min_keyword_length = 2 },
        },
      },
    })
    vim.api.nvim_set_hl(0, 'BlinkCmpMenuBorder', { link = 'FloatBorder' })
    vim.api.nvim_set_hl(0, 'BlinkCmpDocBorder', { link = 'FloatBorder' })
    vim.opt.autocomplete = false
    vim.lsp.config('*', { capabilities = blink.get_lsp_capabilities() })
  end
end

for server, command in pairs({ clangd = 'clangd', jdtls = 'jdtls', pyright = 'pyright-langserver' }) do
  if vim.fn.executable(command) == 1 then
    vim.lsp.enable(server)
  end
end
