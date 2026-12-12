local tools = require('config.tools')

return {
  filetypes = { 'java' },
  root_dir = function(buf, on_dir)
    local file = vim.api.nvim_buf_get_name(buf)
    on_dir(vim.fs.root(file, { 'pom.xml', 'build.gradle', 'build.gradle.kts', '.git' }) or vim.fs.dirname(file))
  end,
  cmd = function(dispatchers, config)
    local command = assert(tools.jdtls_command(), 'JDT LS launcher is unavailable')
    local data = vim.fs.joinpath(vim.fn.stdpath('cache'), 'jdtls', vim.fn.sha256(config.root_dir))
    vim.fn.mkdir(data, 'p')
    return vim.lsp.rpc.start(vim.list_extend(command, { '-data', data }), dispatchers)
  end,
}
