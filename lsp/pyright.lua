local tools = require('config.tools')

return {
  cmd = { 'pyright-langserver', '--stdio' },
  filetypes = { 'python' },
  root_dir = function(buf, on_dir)
    on_dir(tools.python_root(vim.api.nvim_buf_get_name(buf)))
  end,
  on_init = function(client)
    local interpreter = tools.python(vim.fs.joinpath(client.root_dir, 'main.py'))
    if interpreter then
      client.settings.python = { pythonPath = interpreter }
      client:notify('workspace/didChangeConfiguration', { settings = client.settings })
    end
  end,
}
