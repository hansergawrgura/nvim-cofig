local M = {}

function M.check()
  local tools = require('config.tools')
  vim.health.start('Neovim toolchain')

  local compiler = tools.gnu_compiler('c')
  if compiler then
    vim.health.ok(compiler .. ' and ' .. tools.gnu_compiler('cpp'))
  else
    vim.health.warn(tools.gcc_setup)
  end
  local java, javac = tools.java_pair()
  if java and javac then
    vim.health.ok(java .. ' and ' .. javac)
  else
    vim.health.warn('Install a JDK and set JAVA_HOME or add its bin directory to PATH')
  end

  local file = vim.api.nvim_buf_get_name(0)
  local python = tools.python(file ~= '' and file or vim.fs.joinpath(vim.uv.cwd(), 'main.py'))
  if python then
    vim.health.ok('Python: ' .. python)
  else
    vim.health.warn('Install Python 3 or activate a virtual environment')
  end

  local clangd = vim.fn.exepath(tools.windows and 'clangd.exe' or 'clangd')
  if clangd ~= '' then
    vim.health.ok('clangd: ' .. clangd)
  else
    vim.health.warn('Install clangd and check PATH')
  end
  local jdtls = tools.jdtls_command()
  local pyright = tools.pyright_command()
  if jdtls then
    vim.health.ok('JDT LS: ' .. table.concat(jdtls, ' '))
  else
    vim.health.warn('Install Eclipse JDT LS and set JDTLS_HOME or add its launcher to PATH')
  end
  if pyright then
    vim.health.ok('Pyright: ' .. table.concat(pyright, ' '))
  else
    vim.health.warn('Install Pyright and check the npm global executable directory on PATH')
  end
end

return M
